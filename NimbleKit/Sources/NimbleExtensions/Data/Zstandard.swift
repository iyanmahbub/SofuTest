import Foundation
import CNativeZstd

public enum Zstandard {
    public enum DecodeError: Error { case invalidFrame, outputLimit }

    public static func decompress(_ data: Data, limit: Int = 256 * 1024 * 1024) throws -> Data {
        guard !data.isEmpty, limit > 0, let stream = ZSTD_createDStream() else {
            throw DecodeError.invalidFrame
        }
        defer { ZSTD_freeDStream(stream) }
        guard ZSTD_isError(ZSTD_initDStream(stream)) == 0 else { throw DecodeError.invalidFrame }
        // Reject frames requesting an unbounded decoder window, including unknown-size frames.
        guard ZSTD_isError(ZSTD_DCtx_setParameter(stream, ZSTD_d_windowLogMax, 28)) == 0 else {
            throw DecodeError.invalidFrame
        }
        return try data.withUnsafeBytes { source in
            var input = ZSTD_inBuffer(src: source.baseAddress, size: source.count, pos: 0)
            var result = Data()
            var scratch = [UInt8](repeating: 0, count: 64 * 1024)
            var remaining = 1
            repeat {
                let before = input.pos
                try scratch.withUnsafeMutableBytes { bytes in
                    var output = ZSTD_outBuffer(dst: bytes.baseAddress, size: bytes.count, pos: 0)
                    remaining = ZSTD_decompressStream(stream, &output, &input)
                    guard ZSTD_isError(remaining) == 0 else { throw DecodeError.invalidFrame }
                    guard output.pos <= limit - result.count else { throw DecodeError.outputLimit }
                    result.append(bytes.bindMemory(to: UInt8.self).baseAddress!, count: output.pos)
                    if before == input.pos && output.pos == 0 { throw DecodeError.invalidFrame }
                }
            } while remaining != 0 || input.pos < input.size
            return result
        }
    }
}
