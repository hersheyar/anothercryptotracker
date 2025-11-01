//
//  JSONFile.swift
//  AnotherCryptoTracker
//
//  Created by Andrew Hershey on 10/28/25.
//

import SwiftUI
import UniformTypeIdentifiers

public struct JSONFile: FileDocument {
    public static var readableContentTypes: [UTType] = [.json]
    
    public var data: Data
    
    public init(data: Data) {
        self.data = data
    }
    
    public init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.data = data
    }
    
    public func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        return FileWrapper(regularFileWithContents: data)
    }
}
