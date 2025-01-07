/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng

import std.io.*
/*
 * Copyright (C) 2024 Huawei Device Co., Ltd.
 * Based on crc32.js originally written by
 * Copyright (c) 2016 David Mzareulyan
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */
class Parser{
    let apng = APNG();
    var preDataParts: ArrayList<UInt8> = ArrayList<UInt8>();
    var postDataParts: ArrayList<UInt8> = ArrayList<UInt8>();
    var headerDataBytes = Array<UInt8>();
    var frame = Frame();
    var frameNumber = 0;

    var errNotPNG = Exception('Not a PNG');
    var errNotAPNG = Exception('Not an animated PNG');

    public func isNotPNG(err: Exception) {
        return err.message == errNotPNG.message;
    }
//    public func readBufferToNumber(byteArrayStream: ByteArrayStream, length: Int64) : ?Float64{
//        let arr2 = Array<Byte>(length, item: 0)
//        byteArrayStream.read(arr2)
//        var s = String.fromUtf8(arr2)
//        return s as Float64
//    }

    public func isNotAPNG(err: Exception) {
        return err.message == errNotAPNG.message;
    }

    var PNGSignature: Array<UInt8> = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
    var isAnimated = false;
    func calledFunc(type1: String, bytes: Array<UInt8>, off: Int64, length: Int64) : ?Bool{
//        let byteArrayStream = ByteArrayStream();
//        byteArrayStream.write(bytes);
        match (type1) {
            case 'IHDR' =>
                headerDataBytes = bytes.slice(off + 8, length)
                apng.width = Float64(readUInt32(bytes, off + 8, 4))
                apng.height = Float64(readUInt32(bytes, off + 12, 4))
                return true
            case 'acTL' =>
                apng.numPlays = Float64(readUInt32(bytes, off + 12, 4))
                return true
            case 'fcTL' =>
                apng.frames.append(frame);
                frameNumber++;
                frame = Frame()
                frame.width = Float64(readUInt32(bytes, off + 12, 4))
                frame.height = Float64(readUInt32(bytes, off + 16, 4))
                frame.left = Float64(readUInt32(bytes, off + 20, 4))
                frame.top = Float64(readUInt32(bytes, off + 24, 4))
                let delayN = Float64(readUInt32(bytes, off + 28, 2))
                var delayD = Float64(readUInt32(bytes, off + 30, 2))
                if (delayD == 0.0) {
                    delayD = 100.0
                }
                frame.delay = Float64(1000.0 * delayN / delayD)
                if (frame.delay <= 10.0) {
                    frame.delay = 100.0
                }
                apng.playTime += frame.delay
                frame.disposeOp = Float64(readUInt32(bytes, off + 32, 1))
                frame.blendOp = Float64(readUInt32(bytes, off + 33, 1))
                frame.dataParts = ArrayList()
                if (frameNumber == 0 && frame.disposeOp == 2.0) {
                    frame.disposeOp = 1.0
                }
                return true
            case 'fdAT' =>
                frame.dataParts.append(bytes.slice(off + 8 + 4, length - 4));
                return true
            case 'IDAT' =>
                frame.dataParts.append(bytes.slice(off + 8, length));
                return true
            case 'IEND' =>
                postDataParts.appendAll(subBuffer(bytes, off, Int8(12 + length)));
                return true
            case _ =>
                preDataParts.appendAll(subBuffer(bytes, off, Int8(12 + length)));
                return true
        };
    }
    func calledFunc2(type1: String, bytes: Array<UInt8>, off: Int64, length: Int64) : ?Bool{
        var bb = (type1 == 'acTL')
        isAnimated = bb
        return !bb
    }
    public func parseAPNG(buffer: Array<UInt8>) : APNG {
        let bytes = buffer;
        var i = 0;
        while (i < PNGSignature.size) {
            if (bytes[i] != UInt8(PNGSignature[i])) {
                apng.isAPNG = false
                throw errNotAPNG;
            }
            i += 1
        }

        eachChunk(
            bytes,
            {
              type1: String, bytes: Array<UInt8>, off: Int64, length: Int64 => calledFunc2(type1, bytes, off, length)
            }
        );

        if (!isAnimated) {
            apng.isAPNG = false
            throw errNotAPNG;
        }

        eachChunk(
            bytes,
            {
                type1: String, bytes: Array<UInt8>, off: Int64, length: Int64 => calledFunc(type1, bytes, off, length)
            }
        );

        apng.frames.append(frame);

        if (apng.frames.size == 0) {
            apng.isAPNG = false
            throw errNotAPNG;
        }
        for (frame in apng.frames) {
            var bb: ArrayList<Array<UInt8>> = ArrayList();
            bb.append(PNGSignature);
            var a = makeDWordArray(Int64(frame.width))
            a.copyTo(headerDataBytes, 0, 0, a.size)
            var b = makeDWordArray(Int64(frame.height))
            b.copyTo(headerDataBytes, 0, 4, b.size)
            bb.append(makeChunkBytes('IHDR', headerDataBytes));
            bb.append(preDataParts.toArray());
            for (p in frame.dataParts) {
                bb.append(makeChunkBytes('IDAT', p))
            }
            bb.append(postDataParts.toArray());
            frame.imageBuffer = bb
            frame.dataParts = ArrayList()
            bb = ArrayList()
        }
        return apng;
    }

    func eachChunk(bytes: Array<UInt8>, callback: (type1: String, bytes: Array<UInt8>, off: Int64, length: Int64) -> ?Bool) {
        let byteArrayStream = ByteArrayStream();
        byteArrayStream.write(bytes);
        var off : Int64 = 8;
        var type1 = '';
        var length : Int64 = 0;
        var res = false;
        do {
            length = Int64(readUInt32(bytes, off, 4))
            type1 = readString(bytes, off + 4, 4)
            res = callback(type1, bytes, off, length).getOrThrow()
            off += 12 + Int64(length)
        } while (res != false && type1 != 'IEND' && off < bytes.size);
    }

    func readUInt32(bytes: Array<UInt8>, off: Int64, length: Int64) {
        var chars = bytes.slice(off, length);
        var res : UInt32 = 0
        if (length == 4) {
            res = UInt32((UInt32(chars[0]) << 24) | (UInt32(chars[1]) << 16) | (UInt32(chars[2]) << 8) | UInt32(chars[3]))
        } else if (length == 2) {
            res = UInt32((UInt32(chars[0]) << 8) | UInt32(chars[1]))
        } else {
            res = UInt32(chars[0])
        }
        return res;
    }

    func readString(bytes: Array<UInt8>, off: Int64, length: Int64) {
        var chars = bytes.slice(off, length);
        var res = ""
        for (i in chars) {
            res += Rune(i).toString()
        }
        return res;
    }

    func copyArray(arr1: ArrayList<UInt8>, arr2: ArrayList<UInt8>) {
        var i = 0
        while (i < 0) {
        }
    }

    func makeStringArray(x: String) {
        let res = Array<UInt8>(x.size, {i => UInt8(i + 0)})
        var i = 0;
        while (i < x.size) {
            var a: UInt8 = UInt8(UInt32(x.toRuneArray()[i]))
            res[i] = a
            i += 1
        }
        return res;
    }

    func subBuffer(bytes: Array<UInt8>, start: Int64, length: Int8) {
        var a = Array<UInt8>(Int64(length), {i => UInt8(i + 0)})
        var b = bytes.slice(start, Int64(length))
        a = b
        return a;
    }

    func makeChunkBytes(type1: String, dataBytes: Array<UInt8>) {
        var crcLen = type1.size + dataBytes.size;
        var bytes = Array<UInt8>(crcLen + 8, {i => UInt8(i - i)});
        bytes[0] = UInt8((dataBytes.size >> 24) & 0xff); // 最高字节
        bytes[1] = UInt8((dataBytes.size >> 16) & 0xff); // 次高字节
        bytes[2] = UInt8((dataBytes.size >> 8) & 0xff);  // 次低字节
        bytes[3] = UInt8(dataBytes.size & 0xff);         // 最低字节

        var b = makeStringArray(type1)
        b.copyTo(bytes, 0, 4, b.size)
        dataBytes.copyTo(bytes, 0, 8, dataBytes.size)
        let crc = crc32(bytes, start: 4, length: crcLen);

        bytes[crcLen + 4] = UInt8((crc >> 24) & 0xff); // 最高字节
        bytes[crcLen + 5] = UInt8((crc >> 16) & 0xff); // 次高字节
        bytes[crcLen + 6] = UInt8((crc >> 8) & 0xff);  // 次低字节
        bytes[crcLen + 7] = UInt8(crc & 0xff);
        return bytes;
    };

    func makeDWordArray(x: Int64): Array<UInt8> {
        return [UInt8((x >> 24) & 0xff), UInt8((x >> 16) & 0xff), UInt8((x >> 8) & 0xff), UInt8(x & 0xff)];
    };
}