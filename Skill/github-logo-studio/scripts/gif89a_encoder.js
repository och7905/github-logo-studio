#!/usr/bin/env node
/**
 * Zero-dependency GIF89a encoder with:
 *  - Weighted median-cut 255-color adaptive palette (index 0 = transparent A < 128)
 *  - Optional --bgra in-place conversion (for fast PowerShell System.Drawing dumps)
 *  - Optional --dither selective 4x4 Bayer debanding ONLY on dark gradient tones
 *  - Dirty-rectangle delta cropping (disposal=1) for tiny GitHub-friendly file sizes
 *  - NETSCAPE2.0 infinite loop
 *  - Verified LZW codeSize bump condition: nextCode > (1 << codeSize) && codeSize < 12
 *
 * CLI usage:
 *   node gif89a_encoder.js --dir <raw_dir> --prefix <pfx> --width <W> --height <H> --frames <N> --delay <cs> --out <out.gif> [--bgra] [--dither]
 */
const fs = require("fs");
const path = require("path");

const BAYER4 = [
  [ 0/16 - 0.5,  8/16 - 0.5,  2/16 - 0.5, 10/16 - 0.5],
  [12/16 - 0.5,  4/16 - 0.5, 14/16 - 0.5,  6/16 - 0.5],
  [ 3/16 - 0.5, 11/16 - 0.5,  1/16 - 0.5,  9/16 - 0.5],
  [15/16 - 0.5,  7/16 - 0.5, 13/16 - 0.5,  5/16 - 0.5],
];

function buildPalette(framesRgba, w, h, maxColors = 255) {
  const hist = new Map();
  for (let f = 0; f < framesRgba.length; f++) {
    const buf = framesRgba[f];
    const step = f === 0 ? 1 : 2;
    for (let i = 0; i < w * h; i += step) {
      const idx = i * 4;
      if (buf[idx + 3] < 128) continue;
      const r = buf[idx] & 0xfc;
      const g = buf[idx + 1] & 0xfc;
      const b = buf[idx + 2] & 0xfc;
      const key = (r << 16) | (g << 8) | b;
      const cur = hist.get(key);
      if (cur) {
        cur.count++;
        cur.rs += buf[idx];
        cur.gs += buf[idx + 1];
        cur.bs += buf[idx + 2];
      } else {
        hist.set(key, { count: 1, rs: buf[idx], gs: buf[idx + 1], bs: buf[idx + 2] });
      }
    }
  }

  const items = [];
  for (const v of hist.values()) {
    items.push({
      r: Math.round(v.rs / v.count),
      g: Math.round(v.gs / v.count),
      b: Math.round(v.bs / v.count),
      count: v.count,
    });
  }

  if (items.length <= maxColors) {
    const pal = [[0, 0, 0]]; // index 0 = transparent
    for (const it of items) pal.push([it.r, it.g, it.b]);
    while (pal.length < 256) pal.push([0, 0, 0]);
    return pal;
  }

  function makeBox(arr) {
    let minR = 255, maxR = 0, minG = 255, maxG = 0, minB = 255, maxB = 0, total = 0;
    for (const p of arr) {
      if (p.r < minR) minR = p.r; if (p.r > maxR) maxR = p.r;
      if (p.g < minG) minG = p.g; if (p.g > maxG) maxG = p.g;
      if (p.b < minB) minB = p.b; if (p.b > maxB) maxB = p.b;
      total += p.count;
    }
    const rR = maxR - minR, rG = maxG - minG, rB = maxB - minB;
    const axis = rR >= rG && rR >= rB ? "r" : rG >= rB ? "g" : "b";
    return { arr, axis, range: Math.max(rR, rG, rB), total };
  }

  const boxes = [makeBox(items)];
  while (boxes.length < maxColors) {
    let bestIdx = -1;
    let bestScore = -1;
    for (let i = 0; i < boxes.length; i++) {
      if (boxes[i].arr.length < 2 || boxes[i].range === 0) continue;
      const score = boxes[i].range * Math.log2(boxes[i].total + 2);
      if (score > bestScore) {
        bestScore = score;
        bestIdx = i;
      }
    }
    if (bestIdx === -1) break;
    const box = boxes.splice(bestIdx, 1)[0];
    box.arr.sort((a, b) => a[box.axis] - b[box.axis]);
    const half = box.total / 2;
    let acc = 0;
    let split = 1;
    for (let i = 0; i < box.arr.length - 1; i++) {
      acc += box.arr[i].count;
      split = i + 1;
      if (acc >= half) break;
    }
    boxes.push(makeBox(box.arr.slice(0, split)));
    boxes.push(makeBox(box.arr.slice(split)));
  }

  const pal = [[0, 0, 0]]; // index 0 = transparent
  for (const box of boxes) {
    let rs = 0, gs = 0, bs = 0, tot = 0;
    for (const p of box.arr) {
      rs += p.r * p.count;
      gs += p.g * p.count;
      bs += p.b * p.count;
      tot += p.count;
    }
    pal.push([Math.round(rs / tot), Math.round(gs / tot), Math.round(bs / tot)]);
  }
  while (pal.length < 256) pal.push([0, 0, 0]);
  return pal;
}

function createColorMapper(palette) {
  const cache = new Map();
  return function nearest(r, g, b) {
    const key = (r << 16) | (g << 8) | b;
    const hit = cache.get(key);
    if (hit !== undefined) return hit;
    let best = 1;
    let bestD = Infinity;
    for (let i = 1; i < palette.length; i++) {
      const dr = r - palette[i][0];
      const dg = g - palette[i][1];
      const db = b - palette[i][2];
      const d = dr * dr * 3 + dg * dg * 4 + db * db * 2;
      if (d < bestD) {
        bestD = d;
        best = i;
        if (d === 0) break;
      }
    }
    cache.set(key, best);
    return best;
  };
}

function lzwEncode(indices, minCodeSize) {
  const clearCode = 1 << minCodeSize;
  const endCode = clearCode + 1;
  let codeSize = minCodeSize + 1;
  let nextCode = endCode + 1;
  const maxDictSize = 4096;

  const dict = new Int32Array(maxDictSize * 256);
  dict.fill(-1);

  const bytes = [];
  let bitBuf = 0;
  let bitLen = 0;

  function emit(code) {
    bitBuf |= code << bitLen;
    bitLen += codeSize;
    while (bitLen >= 8) {
      bytes.push(bitBuf & 0xff);
      bitBuf >>= 8;
      bitLen -= 8;
    }
  }

  emit(clearCode);
  let prefix = indices[0];

  for (let i = 1; i < indices.length; i++) {
    const k = indices[i];
    const slot = (prefix << 8) | k;
    const found = dict[slot];
    if (found !== -1) {
      prefix = found;
    } else {
      emit(prefix);
      if (nextCode < maxDictSize) {
        dict[slot] = nextCode++;
        // Verified fix: bump when nextCode > (1 << codeSize), NOT ===
        if (nextCode > (1 << codeSize) && codeSize < 12) {
          codeSize++;
        }
      } else {
        emit(clearCode);
        dict.fill(-1);
        codeSize = minCodeSize + 1;
        nextCode = endCode + 1;
      }
      prefix = k;
    }
  }
  emit(prefix);
  emit(endCode);
  if (bitLen > 0) bytes.push(bitBuf & 0xff);
  return Buffer.from(bytes);
}

function writeSubBlocks(chunks, data) {
  let pos = 0;
  while (pos < data.length) {
    const n = Math.min(255, data.length - pos);
    chunks.push(Buffer.from([n]));
    chunks.push(data.subarray(pos, pos + n));
    pos += n;
  }
  chunks.push(Buffer.from([0x00]));
}

function encodeGifFromFrames(framesRgba, w, h, delayCs, opts = {}) {
  const { ditherDarkGradients = false } = opts;
  const palette = buildPalette(framesRgba, w, h, 255);
  const mapColor = createColorMapper(palette);

  const quantized = framesRgba.map((buf) => {
    const idxArr = new Uint8Array(w * h);
    for (let y = 0; y < h; y++) {
      const brow = BAYER4[y & 3];
      const row = y * w;
      for (let x = 0; x < w; x++) {
        const i = row + x;
        const o = i * 4;
        if (buf[o + 3] < 128) { idxArr[i] = 0; continue; }
        let r = buf[o], g = buf[o + 1], b = buf[o + 2];
        if (ditherDarkGradients) {
          const lum = r * 0.299 + g * 0.587 + b * 0.114;
          if (lum < 68 && r < 95 && g < 95 && b < 115) {
            const d = brow[x & 3] * 5.0;
            r = Math.max(0, Math.min(255, Math.round(r + d)));
            g = Math.max(0, Math.min(255, Math.round(g + d)));
            b = Math.max(0, Math.min(255, Math.round(b + d)));
          }
        }
        idxArr[i] = mapColor(r, g, b);
      }
    }
    return idxArr;
  });

  const chunks = [];
  chunks.push(Buffer.from("GIF89a", "ascii"));
  const lsd = Buffer.alloc(7);
  lsd.writeUInt16LE(w, 0);
  lsd.writeUInt16LE(h, 2);
  lsd[4] = 0xf7; // GCT=1, 256 colors
  lsd[5] = 0;    // bg index 0 (transparent)
  lsd[6] = 0;
  chunks.push(lsd);

  const gct = Buffer.alloc(256 * 3);
  for (let i = 0; i < 256; i++) {
    gct[i * 3] = palette[i][0];
    gct[i * 3 + 1] = palette[i][1];
    gct[i * 3 + 2] = palette[i][2];
  }
  chunks.push(gct);

  // NETSCAPE2.0 infinite loop
  chunks.push(Buffer.from([
    0x21, 0xff, 0x0b,
    0x4e, 0x45, 0x54, 0x53, 0x43, 0x41, 0x50, 0x45, 0x32, 0x2e, 0x30,
    0x03, 0x01, 0x00, 0x00, 0x00,
  ]));

  // Auto-detect whether any opaque pixel becomes transparent between consecutive frames.
  // If so, disposal=2 (restore to transparent background) is REQUIRED to prevent ghost trails
  // in Chrome/GitHub/Photos (e.g., bobbing pixel icons, hopping badges, shrinking sparkles).
  let needsClear = false;
  if (opts.disposal === 2) {
    needsClear = true;
  } else if (opts.disposal !== 1) {
    outer: for (let f = 1; f < quantized.length; f++) {
      const prev = quantized[f - 1];
      const cur = quantized[f];
      for (let i = 0; i < prev.length; i++) {
        if (prev[i] !== 0 && cur[i] === 0) {
          needsClear = true;
          break outer;
        }
      }
    }
  }

  const minCodeSize = 8;
  for (let f = 0; f < quantized.length; f++) {
    const cur = quantized[f];
    let left = 0, top = 0, fw = w, fh = h;
    let payload;

    if (needsClear || f === 0) {
      payload = cur;
    } else {
      const prev = quantized[f - 1];
      let minX = w, maxX = -1, minY = h, maxY = -1;
      for (let y = 0; y < h; y++) {
        const row = y * w;
        for (let x = 0; x < w; x++) {
          if (cur[row + x] !== prev[row + x]) {
            if (x < minX) minX = x;
            if (x > maxX) maxX = x;
            if (y < minY) minY = y;
            if (y > maxY) maxY = y;
          }
        }
      }
      if (maxX < minX) {
        left = 0; top = 0; fw = 1; fh = 1;
        payload = new Uint8Array([0]);
      } else {
        left = minX; top = minY;
        fw = maxX - minX + 1;
        fh = maxY - minY + 1;
        payload = new Uint8Array(fw * fh);
        for (let y = 0; y < fh; y++) {
          const srcRow = (top + y) * w + left;
          const dstRow = y * fw;
          for (let x = 0; x < fw; x++) {
            const c = cur[srcRow + x];
            payload[dstRow + x] = c === prev[srcRow + x] ? 0 : c;
          }
        }
      }
    }

    const gce = Buffer.alloc(8);
    gce[0] = 0x21; gce[1] = 0xf9; gce[2] = 0x04;
    // disposal=2 (0x09) restores to background color (transparent) before next frame;
    // disposal=1 (0x05) leaves frame in place (safe only when no opaque pixel turns transparent).
    gce[3] = needsClear ? 0x09 : 0x05;
    gce.writeUInt16LE(delayCs, 4);
    gce[6] = 0x00;
    gce[7] = 0x00;
    chunks.push(gce);

    const imgd = Buffer.alloc(10);
    imgd[0] = 0x2c;
    imgd.writeUInt16LE(left, 1);
    imgd.writeUInt16LE(top, 3);
    imgd.writeUInt16LE(fw, 5);
    imgd.writeUInt16LE(fh, 7);
    imgd[9] = 0x00;
    chunks.push(imgd);

    chunks.push(Buffer.from([minCodeSize]));
    writeSubBlocks(chunks, lzwEncode(payload, minCodeSize));
  }

  chunks.push(Buffer.from([0x3b]));
  return Buffer.concat(chunks);
}

function encodeGifFromRawDir(dir, prefix, w, h, frameCount, delayCs, opts = {}) {
  const frames = [];
  const pad = Math.max(2, String(frameCount - 1).length);
  for (let i = 0; i < frameCount; i++) {
    const p = path.join(dir, `${prefix}_${String(i).padStart(pad, "0")}.rgba`);
    const buf = fs.readFileSync(p);
    if (opts.bgra) {
      for (let o = 0; o < buf.length; o += 4) {
        const b = buf[o];
        buf[o] = buf[o + 2];
        buf[o + 2] = b;
      }
    }
    frames.push(buf);
  }
  return encodeGifFromFrames(frames, w, h, delayCs, opts);
}

module.exports = { buildPalette, createColorMapper, lzwEncode, encodeGifFromFrames, encodeGifFromRawDir };

if (require.main === module) {
  const args = process.argv.slice(2);
  const get = (k, def) => {
    const i = args.indexOf(k);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : def;
  };
  const dir = get("--dir");
  const prefix = get("--prefix");
  const w = Number(get("--width"));
  const h = Number(get("--height"));
  const frameCount = Number(get("--frames"));
  const delayCs = Number(get("--delay", "10"));
  const out = get("--out");
  const bgra = args.includes("--bgra");
  const ditherDarkGradients = args.includes("--dither");

  if (!dir || !prefix || !w || !h || !frameCount || !out) {
    console.error("Usage: node gif89a_encoder.js --dir <raw_dir> --prefix <pfx> --width <W> --height <H> --frames <N> --delay <cs> --out <out.gif> [--bgra] [--dither]");
    process.exit(1);
  }

  const gifBuf = encodeGifFromRawDir(dir, prefix, w, h, frameCount, delayCs, { bgra, ditherDarkGradients });
  fs.mkdirSync(path.dirname(path.resolve(out)), { recursive: true });
  fs.writeFileSync(out, gifBuf);
  console.log(`Saved ${out}: ${gifBuf.length.toLocaleString()} bytes (${w}x${h}, ${frameCount} frames, delay=${delayCs}cs, dither=${ditherDarkGradients})`);
}
