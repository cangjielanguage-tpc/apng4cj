/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng

private func unsignedRightShift(value: Int64, shift: Int64): Int64 {
    if (shift == 0) {
        return value
    }
    if (value >= 0) {
        return value >> shift
    }
    return (value >> shift) & (0x7FFFFFFF >> (shift - 1))
}

public func crc32(bytes: Array<UInt8>, start!: Int64 = 0, length!: Int64 = bytes.size - start) {
    let table = Array<Int64>(256, {i => i + 0})
    var index = 0
    while (index < 256) {
        var c = index
        var k = 0
        while (k < 8) {
            if ((c & 1) != 0) {
                c = (0xEDB88320 & 0xFFFFFFFF) ^ unsignedRightShift(c, 1)
            } else {
                c = unsignedRightShift(c, 1)
            }
            k += 1
        }
        table[index] = c & 0xFFFFFFFF
        index += 1
    }

    var crc = -1
    var i = start
    var l = start + length
    while (i < l) {
        crc = unsignedRightShift(crc, 8) ^ table[(crc ^ Int64(bytes[i])) & 0xFF]
        crc = crc & 0xFFFFFFFF
        i += 1
    }
    return (crc ^ (-1)) & 0xFFFFFFFF
}