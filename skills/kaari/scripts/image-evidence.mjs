#!/usr/bin/env node

import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { deflateSync, inflateSync } from 'node:zlib';

const PNG_SIGNATURE = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
const MAX_DECODED_BYTES = 512 * 1024 * 1024;
const MAX_SAMPLES = 4096;

const CRC_TABLE = new Uint32Array(256);
for (let n = 0; n < CRC_TABLE.length; n += 1) {
  let value = n;
  for (let bit = 0; bit < 8; bit += 1) {
    value = (value & 1) === 1 ? (0xedb88320 ^ (value >>> 1)) : (value >>> 1);
  }
  CRC_TABLE[n] = value >>> 0;
}

function fail(message) {
  throw new Error(message);
}

function crc32(parts) {
  let crc = 0xffffffff;
  for (const part of parts) {
    for (const byte of part) {
      crc = CRC_TABLE[(crc ^ byte) & 0xff] ^ (crc >>> 8);
    }
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function checkedProduct(...values) {
  let result = 1;
  for (const value of values) {
    result *= value;
    if (!Number.isSafeInteger(result) || result > MAX_DECODED_BYTES) {
      fail(`decoded image exceeds the ${MAX_DECODED_BYTES}-byte safety limit`);
    }
  }
  return result;
}

function parsePng(file) {
  if (file.length < PNG_SIGNATURE.length || !file.subarray(0, 8).equals(PNG_SIGNATURE)) {
    fail('invalid PNG signature');
  }

  let offset = PNG_SIGNATURE.length;
  let chunkIndex = 0;
  let header;
  let palette;
  let transparency;
  let seenPlte = false;
  let seenTrns = false;
  let seenIdat = false;
  let idatEnded = false;
  let seenIend = false;
  const idatParts = [];

  while (offset < file.length) {
    if (file.length - offset < 12) fail('truncated PNG chunk');

    const length = file.readUInt32BE(offset);
    const typeStart = offset + 4;
    const dataStart = typeStart + 4;
    const crcStart = dataStart + length;
    const chunkEnd = crcStart + 4;
    if (!Number.isSafeInteger(chunkEnd) || chunkEnd > file.length) {
      fail('PNG chunk length exceeds file boundary');
    }

    const typeBytes = file.subarray(typeStart, dataStart);
    const type = typeBytes.toString('ascii');
    if (!/^[A-Za-z]{4}$/.test(type) || !/[A-Z]/.test(type[2])) {
      fail(`invalid PNG chunk type at byte ${offset}`);
    }

    const data = file.subarray(dataStart, crcStart);
    const expectedCrc = file.readUInt32BE(crcStart);
    const actualCrc = crc32([typeBytes, data]);
    if (actualCrc !== expectedCrc) fail(`CRC mismatch in ${type} chunk`);

    if (seenIdat && type !== 'IDAT') idatEnded = true;

    switch (type) {
      case 'IHDR': {
        if (chunkIndex !== 0 || header) fail('IHDR must be the first and only header chunk');
        if (length !== 13) fail('IHDR must contain exactly 13 bytes');

        const width = data.readUInt32BE(0);
        const height = data.readUInt32BE(4);
        const bitDepth = data[8];
        const colorType = data[9];
        const compression = data[10];
        const filter = data[11];
        const interlace = data[12];

        if (width === 0 || height === 0) fail('PNG dimensions must be positive');
        if (bitDepth !== 8) fail(`unsupported PNG bit depth: ${bitDepth}; expected 8`);
        if (![0, 2, 3, 4, 6].includes(colorType)) {
          fail(`unsupported PNG color type: ${colorType}`);
        }
        if (compression !== 0 || filter !== 0) fail('unsupported PNG compression or filter method');
        if (interlace !== 0) fail('interlaced PNGs are unsupported');

        header = { width, height, colorType };
        break;
      }

      case 'PLTE':
        if (!header || seenIdat || seenPlte) fail('PLTE is duplicated or out of order');
        if (header.colorType === 0 || header.colorType === 4) {
          fail('PLTE is not permitted for grayscale PNGs');
        }
        if (length === 0 || length > 768 || length % 3 !== 0) fail('invalid PLTE length');
        palette = Buffer.from(data);
        seenPlte = true;
        break;

      case 'tRNS':
        if (!header || seenIdat || seenTrns) fail('tRNS is duplicated or out of order');
        if (header.colorType === 0 && length !== 2) fail('grayscale tRNS must contain 2 bytes');
        if (header.colorType === 2 && length !== 6) fail('truecolor tRNS must contain 6 bytes');
        if (header.colorType === 3) {
          if (!palette) fail('indexed tRNS requires an earlier PLTE chunk');
          if (length > palette.length / 3) fail('indexed tRNS exceeds the palette size');
        }
        if (header.colorType === 4 || header.colorType === 6) {
          fail('tRNS is not permitted for color types that already contain alpha');
        }
        transparency = Buffer.from(data);
        seenTrns = true;
        break;

      case 'IDAT':
        if (!header) fail('IDAT appears before IHDR');
        if (idatEnded) fail('IDAT chunks must be consecutive');
        if (header.colorType === 3 && !palette) fail('indexed PNG is missing PLTE before IDAT');
        seenIdat = true;
        idatParts.push(Buffer.from(data));
        break;

      case 'IEND':
        if (!header || !seenIdat) fail('IEND appears before required image data');
        if (length !== 0) fail('IEND must be empty');
        seenIend = true;
        offset = chunkEnd;
        if (offset !== file.length) fail('trailing bytes or chunks after IEND');
        break;

      default:
        // The first chunk-name byte distinguishes critical (uppercase) chunks.
        if ((typeBytes[0] & 0x20) === 0) fail(`unsupported critical PNG chunk: ${type}`);
        break;
    }

    chunkIndex += 1;
    offset = chunkEnd;
    if (seenIend) break;
  }

  if (!header) fail('PNG is missing IHDR');
  if (!seenIend) fail('PNG is missing IEND');
  return { ...header, palette, transparency, idatParts };
}

function paeth(left, up, upperLeft) {
  const estimate = left + up - upperLeft;
  const leftDistance = Math.abs(estimate - left);
  const upDistance = Math.abs(estimate - up);
  const upperLeftDistance = Math.abs(estimate - upperLeft);
  if (leftDistance <= upDistance && leftDistance <= upperLeftDistance) return left;
  if (upDistance <= upperLeftDistance) return up;
  return upperLeft;
}

function decodePixels(parsed) {
  const channels = { 0: 1, 2: 3, 3: 1, 4: 2, 6: 4 }[parsed.colorType];
  const rowBytes = checkedProduct(parsed.width, channels);
  const inflatedBytes = checkedProduct(parsed.height, rowBytes + 1);
  const compressed = Buffer.concat(parsed.idatParts);
  if (compressed.length === 0) fail('PNG contains no compressed image data');

  let filtered;
  try {
    filtered = inflateSync(compressed, { maxOutputLength: inflatedBytes });
  } catch (error) {
    fail(`cannot inflate PNG image data: ${error.message}`);
  }
  if (filtered.length !== inflatedBytes) {
    fail(`inflated data length is ${filtered.length}; expected ${inflatedBytes}`);
  }

  const scanlines = Buffer.allocUnsafe(checkedProduct(parsed.height, rowBytes));
  let sourceOffset = 0;
  for (let y = 0; y < parsed.height; y += 1) {
    const filterType = filtered[sourceOffset];
    sourceOffset += 1;
    if (filterType > 4) fail(`unsupported PNG row filter: ${filterType}`);

    const rowOffset = y * rowBytes;
    const previousOffset = rowOffset - rowBytes;
    for (let x = 0; x < rowBytes; x += 1) {
      const encoded = filtered[sourceOffset + x];
      const left = x >= channels ? scanlines[rowOffset + x - channels] : 0;
      const up = y > 0 ? scanlines[previousOffset + x] : 0;
      const upperLeft = y > 0 && x >= channels ? scanlines[previousOffset + x - channels] : 0;
      let predictor = 0;
      if (filterType === 1) predictor = left;
      if (filterType === 2) predictor = up;
      if (filterType === 3) predictor = Math.floor((left + up) / 2);
      if (filterType === 4) predictor = paeth(left, up, upperLeft);
      scanlines[rowOffset + x] = (encoded + predictor) & 0xff;
    }
    sourceOffset += rowBytes;
  }

  const pixelCount = checkedProduct(parsed.width, parsed.height);
  const rgba = Buffer.allocUnsafe(checkedProduct(pixelCount, 4));
  const transparentGray = parsed.colorType === 0 && parsed.transparency
    ? parsed.transparency.readUInt16BE(0)
    : -1;
  const transparentRed = parsed.colorType === 2 && parsed.transparency
    ? parsed.transparency.readUInt16BE(0)
    : -1;
  const transparentGreen = parsed.colorType === 2 && parsed.transparency
    ? parsed.transparency.readUInt16BE(2)
    : -1;
  const transparentBlue = parsed.colorType === 2 && parsed.transparency
    ? parsed.transparency.readUInt16BE(4)
    : -1;

  for (let pixel = 0; pixel < pixelCount; pixel += 1) {
    const source = pixel * channels;
    const target = pixel * 4;
    switch (parsed.colorType) {
      case 0: {
        const gray = scanlines[source];
        rgba[target] = gray;
        rgba[target + 1] = gray;
        rgba[target + 2] = gray;
        rgba[target + 3] = gray === transparentGray ? 0 : 255;
        break;
      }
      case 2: {
        const red = scanlines[source];
        const green = scanlines[source + 1];
        const blue = scanlines[source + 2];
        rgba[target] = red;
        rgba[target + 1] = green;
        rgba[target + 2] = blue;
        rgba[target + 3] = red === transparentRed && green === transparentGreen && blue === transparentBlue
          ? 0
          : 255;
        break;
      }
      case 3: {
        const index = scanlines[source];
        const paletteOffset = index * 3;
        if (!parsed.palette || paletteOffset + 2 >= parsed.palette.length) {
          fail(`palette index ${index} is outside PLTE`);
        }
        rgba[target] = parsed.palette[paletteOffset];
        rgba[target + 1] = parsed.palette[paletteOffset + 1];
        rgba[target + 2] = parsed.palette[paletteOffset + 2];
        rgba[target + 3] = parsed.transparency && index < parsed.transparency.length
          ? parsed.transparency[index]
          : 255;
        break;
      }
      case 4:
        rgba[target] = scanlines[source];
        rgba[target + 1] = scanlines[source];
        rgba[target + 2] = scanlines[source];
        rgba[target + 3] = scanlines[source + 1];
        break;
      case 6:
        rgba[target] = scanlines[source];
        rgba[target + 1] = scanlines[source + 1];
        rgba[target + 2] = scanlines[source + 2];
        rgba[target + 3] = scanlines[source + 3];
        break;
      default:
        fail(`unsupported PNG color type: ${parsed.colorType}`);
    }
  }

  return rgba;
}

function inspect(path) {
  const parsed = parsePng(readFileSync(path));
  const rgba = decodePixels(parsed);
  const pixelCount = parsed.width * parsed.height;
  const sampleCount = Math.min(pixelCount, MAX_SAMPLES);
  const colors = new Set();
  let opaquePixels = 0;

  for (let sample = 0; sample < sampleCount; sample += 1) {
    const pixel = sampleCount === pixelCount
      ? sample
      : Math.floor((sample * (pixelCount - 1)) / (sampleCount - 1));
    const offset = pixel * 4;
    colors.add(rgba.readUInt32BE(offset));
    if (rgba[offset + 3] === 255) opaquePixels += 1;
  }

  const pixelSha256 = createHash('sha256').update(rgba).digest('hex');
  process.stdout.write(
    `${parsed.width}|${parsed.height}|${pixelSha256}|${colors.size}|${opaquePixels}|${sampleCount}\n`,
  );
}

function parseDimension(value, label) {
  if (!/^[1-9][0-9]*$/.test(value)) fail(`${label} must be a positive integer`);
  const number = Number(value);
  if (!Number.isSafeInteger(number) || number > 0xffffffff) fail(`${label} is out of range`);
  return number;
}

function pngChunk(type, data) {
  const typeBytes = Buffer.from(type, 'ascii');
  const chunk = Buffer.allocUnsafe(12 + data.length);
  chunk.writeUInt32BE(data.length, 0);
  typeBytes.copy(chunk, 4);
  data.copy(chunk, 8);
  chunk.writeUInt32BE(crc32([typeBytes, data]), 8 + data.length);
  return chunk;
}

function generate(path, widthText, heightText, seed) {
  const width = parseDimension(widthText, 'width');
  const height = parseDimension(heightText, 'height');
  const rowBytes = checkedProduct(width, 4);
  const raw = Buffer.allocUnsafe(checkedProduct(height, rowBytes + 1));
  const seedBytes = createHash('sha256').update(seed).digest();

  let offset = 0;
  const blockWidth = Math.max(1, Math.ceil(width / 8));
  const blockHeight = Math.max(1, Math.ceil(height / 10));
  for (let y = 0; y < height; y += 1) {
    raw[offset] = 0;
    offset += 1;
    for (let x = 0; x < width; x += 1) {
      const bandX = Math.floor(x / blockWidth);
      const bandY = Math.floor(y / blockHeight);
      raw[offset] = (seedBytes[0] + bandX * 37 + bandY * 17) & 0xff;
      raw[offset + 1] = (seedBytes[7] + bandX * 19 + bandY * 43) & 0xff;
      raw[offset + 2] = (seedBytes[19] + bandX * 11 + bandY * 29) & 0xff;
      raw[offset + 3] = 255;
      if (x === 0 && y === 0 && raw[offset] === 0 && raw[offset + 1] === 0 && raw[offset + 2] === 0) {
        raw[offset + 2] = 1;
      }
      offset += 4;
    }
  }

  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(width, 0);
  ihdr.writeUInt32BE(height, 4);
  ihdr[8] = 8;
  ihdr[9] = 6;
  ihdr[10] = 0;
  ihdr[11] = 0;
  ihdr[12] = 0;

  const output = Buffer.concat([
    PNG_SIGNATURE,
    pngChunk('IHDR', ihdr),
    pngChunk('IDAT', deflateSync(raw, { level: 9 })),
    pngChunk('IEND', Buffer.alloc(0)),
  ]);
  writeFileSync(path, output);
}

function usage() {
  return 'usage: image-evidence.mjs inspect <png> | generate <path> <width> <height> <seed>';
}

try {
  const [command, ...args] = process.argv.slice(2);
  if (command === 'inspect' && args.length === 1) {
    inspect(args[0]);
  } else if (command === 'generate' && args.length === 4) {
    generate(args[0], args[1], args[2], args[3]);
  } else {
    fail(usage());
  }
} catch (error) {
  process.stderr.write(`image-evidence: ${error.message}\n`);
  process.exitCode = 1;
}
