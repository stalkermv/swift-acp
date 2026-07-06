//
//  Logger+ACP.swift
//  ACP
//
//  Logging utility for ACP
//

import Foundation
#if canImport(os)
import os.log

extension Logger {
    /// Default subsystem for ACP logging
    private static var acpSubsystem = "com.acp"

    /// Configure the logging subsystem (call once at initialization)
    public static func configureACPLogging(subsystem: String) {
        acpSubsystem = subsystem
    }

    /// Create a logger for a specific category
    public static func forCategory(_ category: String) -> Logger {
        Logger(subsystem: acpSubsystem, category: category)
    }

    /// Convenience logger for ACP
    public static let acp = Logger.forCategory("ACP")
}
#else

/// Minimal stand-in for `os.Logger` on platforms without OSLog. Debug and
/// info messages are dropped; warnings and errors go to standard error so
/// server-side deployments still surface problems.
public struct Logger: Sendable {
    private let category: String

    fileprivate init(category: String) {
        self.category = category
    }

    public func debug(_ message: @autoclosure () -> String) {}

    public func info(_ message: @autoclosure () -> String) {}

    public func warning(_ message: @autoclosure () -> String) {
        emit("warning", message())
    }

    public func error(_ message: @autoclosure () -> String) {
        emit("error", message())
    }

    private func emit(_ level: String, _ message: String) {
        FileHandle.standardError.write(Data("[ACP:\(category)] \(level): \(message)\n".utf8))
    }
}

extension Logger {
    /// Default subsystem for ACP logging; kept for API parity with OSLog.
    private static let acpSubsystem = "com.acp"

    /// Configure the logging subsystem (no-op without OSLog).
    public static func configureACPLogging(subsystem: String) {}

    /// Create a logger for a specific category
    public static func forCategory(_ category: String) -> Logger {
        Logger(category: category)
    }

    /// Convenience logger for ACP
    public static let acp = Logger.forCategory("ACP")
}
#endif
