import Foundation

enum DebArchiveSafety {
    enum ArchiveError: Error { case unsafePath }

    static func destination(for name: String, in directory: URL) throws -> URL {
        guard !name.isEmpty, !name.hasPrefix("/"), !name.contains("\0"),
              !name.split(separator: "/").contains("..") else { throw ArchiveError.unsafePath }
        let root = directory.standardizedFileURL.resolvingSymlinksInPath()
        let target = root.appendingPathComponent(name).standardizedFileURL.resolvingSymlinksInPath()
        guard target.path.hasPrefix(root.path + "/") else { throw ArchiveError.unsafePath }
        return target
    }
}
