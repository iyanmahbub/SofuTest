//
//  SwiftAR.swift
//  SwiftAR
//
//  Created by nekohaxx on 8/18/24.
//

import Foundation

class AR: NSObject {
	private var _data: Data
	
	init(with url: URL) throws {
		self._data = try Data(contentsOf: url)
		super.init()
	}
	
    func extract() async throws -> [ARFileModel] {
        guard _data.count >= 8, _data.prefix(8) == Data("!<arch>\n".utf8) else { throw ARError.badArchive("Invalid magic") }
        var offset = 8
        var files: [ARFileModel] = []
        while offset < _data.count {
            guard _data.count - offset >= 60 else { throw ARError.badArchive("Truncated header") }
            func field(_ start: Int, _ length: Int) -> String {
                String(data: _data.subdata(in: offset + start..<offset + start + length), encoding: .ascii)?
                    .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            }
            guard field(58, 2) == "`", let size = Int(field(48, 10)), size >= 0,
                  size <= _data.count - offset - 60 else { throw ARError.badArchive("Invalid member size") }
            var name = field(0, 16)
            if name.hasSuffix("/") { name.removeLast() }
            guard !name.isEmpty else { throw ARError.badArchive("Invalid name") }
            files.append(ARFileModel(name: name, modificationDate: Date(timeIntervalSince1970: Double(field(16, 12)) ?? 0),
                                     ownerId: Int(field(28, 6)) ?? 0, groupId: Int(field(34, 6)) ?? 0,
                                     mode: Int(field(40, 8), radix: 8) ?? 0, size: size,
                                     content: _data.subdata(in: offset + 60..<offset + 60 + size)))
            offset += 60 + size
            if offset % 2 != 0 {
                guard offset < _data.count else { throw ARError.badArchive("Missing member padding") }
                offset += 1
            }
        }
        return files
    }
}

enum ARError: Error {
    case badArchive(String)
}
