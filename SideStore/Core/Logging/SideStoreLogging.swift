//
//  SideStoreLogging.swift
//  SideStore
//
//  Created by Magesh K on 8/7/26.
//  Copyright © 2026 SideStore. All rights reserved.
//
import Foundation

public enum SideStoreLogging {
    private static let lock = NSLock()
    private nonisolated(unsafe) static var rawLoggingEnabled: Bool = false

    public static var isLoggingEnabled: Bool {
        lock.withLock { rawLoggingEnabled }
    }

    public static func setLogging(_ enabled: Bool) {
        lock.withLock { rawLoggingEnabled = enabled }
    }
}

private func getFastTimestamp() -> String {
    let now = Date()
    let cal = Calendar.current
    let comps = cal.dateComponents([.year, .month, .day, .hour, .minute, .second, .nanosecond], from: now)
    let ms = (comps.nanosecond ?? 0) / 1_000_000
    return String(format: "%04d-%02d-%02dT%02d:%02d:%02d.%03d",
                  comps.year ?? 0, comps.month ?? 0, comps.day ?? 0,
                  comps.hour ?? 0, comps.minute ?? 0, comps.second ?? 0,
                  ms)
}

private func getTag(level: String) -> String {
    let timestamp = getFastTimestamp()
    return "\(timestamp) \(level): "
}

public func debugLog(_ text: @autoclosure () -> String) {
    let message = formatLogMessage(text())
    if !message.isEmpty && message.allSatisfy({ $0 == "\n" || $0 == "\r" }) {
        print(message, terminator: "")
    } else {
        print("\(getTag(level: "[D]"))\(message)")
        LogBuffer.shared.append(level: "D", text: message)
    }
}

public func verboseLog(_ text: @autoclosure () -> String) {
    if SideStoreLogging.isLoggingEnabled {
        let message = formatLogMessage(text())
        if !message.isEmpty && message.allSatisfy({ $0 == "\n" || $0 == "\r" }) {
            print(message, terminator: "")
        } else {
            print("\(getTag(level: "[V]"))\(message)")
            LogBuffer.shared.append(level: "V", text: message)
        }
    }
}

public func formatLogMessage(_ message: String) -> String {
    guard message.contains("UserInfo=") || 
          message.contains("NSURLErrorDomain") || 
          message.contains("NSErrorFailingURLStringKey=") ||
          message.contains("Error Domain=") else 
    {
        return message
    }
    
    // Extract URL
    var failingURL: String? = nil
    if let urlMatch = message.range(of: "NSErrorFailingURLStringKey=([^,}\\s]+)", options: .regularExpression) {
        let extracted = String(message[urlMatch])
        failingURL = extracted.replacingOccurrences(of: "NSErrorFailingURLStringKey=", with: "")
    } else if let urlMatch = message.range(of: "NSErrorFailingURL=([^,}\\s]+)", options: .regularExpression) {
        let extracted = String(message[urlMatch])
        failingURL = extracted.replacingOccurrences(of: "NSErrorFailingURL=", with: "")
    }
    
    // Extract Domain
    var domain: String? = nil
    if let domainMatch = message.range(of: "Error Domain=([^\\s,]+)", options: .regularExpression) {
        let extracted = String(message[domainMatch])
        domain = extracted.replacingOccurrences(of: "Error Domain=", with: "")
    }
    
    // Extract Code
    var code: String? = nil
    if let codeMatch = message.range(of: "Code=(-?\\d+)", options: .regularExpression) {
        let extracted = String(message[codeMatch])
        code = extracted.replacingOccurrences(of: "Code=", with: "")
    }
    
    // Extract Localized Description
    var desc: String? = nil
    if let descMatch = message.range(of: "\"([^\"]+)\"", options: .regularExpression) {
        desc = String(message[descMatch]).trimmingCharacters(in: CharacterSet(charactersIn: "\""))
    } else if let descMatch = message.range(of: "NSLocalizedDescription=([^,}\n]+)", options: .regularExpression) {
        desc = String(message[descMatch]).replacingOccurrences(of: "NSLocalizedDescription=", with: "")
    }
    
    // Extract Stream Error Code
    var streamCode: String? = nil
    if let streamMatch = message.range(of: "_kCFStreamErrorCodeKey=(\\d+)", options: .regularExpression) {
        streamCode = String(message[streamMatch]).replacingOccurrences(of: "_kCFStreamErrorCodeKey=", with: "")
    }
    
    // Clean Header Line
    var header = message
    if let range = message.range(of: "Error Domain=") {
        header = String(message[..<range.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
    } else if let range = message.range(of: "UserInfo=") {
        header = String(message[..<range.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
    }
    if header.hasSuffix(",") || header.hasSuffix(":") {
        header = String(header.dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
    }
    if header.contains("Failed to load image data") && header.contains("Error loading image") {
        header = header.replacingOccurrences(of: ": Failed to load image data", with: "")
    }
    if let desc = desc, !header.contains(desc) {
        header += ": \(desc)"
    }
    
    var bullets: [String] = [header]
    if let url = failingURL, !url.isEmpty {
        bullets.append("  • url: '\(url)'")
    }
    if let dom = domain, !dom.isEmpty {
        bullets.append("  • domain: '\(dom)'")
    }
    if let c = code {
        bullets.append("  • code: \(c)")
    }
    if let stream = streamCode {
        bullets.append("  • streamErrorCode: \(stream)")
    }
    
    return bullets.joined(separator: "\n")
}

// MARK: - 实时日志缓冲

/// 内存中的环形日志缓冲。所有 debugLog / verboseLog 都会写入一份，
/// 供「实时日志」页面即时查看，无需连电脑或导出。
public final class LogBuffer: @unchecked Sendable {

    public struct Entry: Identifiable, Sendable {
        public let id: UInt64
        public let time: Date
        public let level: String
        public let text: String

        public var stamp: String {
            let f = DateFormatter()
            f.dateFormat = "HH:mm:ss.SSS"
            return f.string(from: time)
        }
    }

    public static let shared = LogBuffer()

    private let lock = NSLock()
    private var storage: [Entry] = []
    private var nextID: UInt64 = 0
    private let capacity: Int

    public init(capacity: Int = 800) {
        self.capacity = max(50, capacity)
    }

    public func append(level: String, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        lock.lock()
        defer { lock.unlock() }
        nextID &+= 1
        storage.append(Entry(id: nextID, time: Date(), level: level, text: trimmed))
        let overflow = storage.count - capacity
        if overflow > 0 {
            storage.removeFirst(overflow)
        }
    }

    public func snapshot() -> [Entry] {
        lock.lock()
        defer { lock.unlock() }
        return storage
    }

    public func clear() {
        lock.lock()
        defer { lock.unlock() }
        storage.removeAll(keepingCapacity: true)
    }

    public func dump() -> String {
        snapshot().map { "[\($0.stamp)] \($0.level) \($0.text)" }.joined(separator: "\n")
    }
}

