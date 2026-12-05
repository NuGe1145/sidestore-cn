//
//  OperationsLoggingControlView.swift
//  SideStore
//
//  Created by Magesh K on 14/01/25.
//  Copyright © 2025 SideStore. All rights reserved.
//

import SwiftUI

private extension Color {
    static let settingsRowBackground = Color.white.opacity(0.15)
    static let settingsDivider = Color.white.opacity(0.15)
}

private let pipelineStepToggles: [(name: String, step: PipelineStep)] = [
    ("Backup App Data",                         .backupAppData),
    ("Cache App",                               .cacheApp),
    ("Change App Icon",                         .changeAppIcon),
    ("Clean Staged App",                        .cleanStagedApp),
    ("Deactivate App",                          .deactivateApp),
    ("Download App",                            .downloadApp),
    ("Export Resigned IPA",                     .exportResignedIPA),
    ("Fetch Provisioning Profiles",             .fetchProvisioningProfiles),
    ("Install App",                             .installApp),
    ("Preflight Checks",                        .preflightChecks),
    ("Prepare App Extension Bundle IDs",        .prepareAppExtensionBundleIDs),
    ("Refresh App",                             .refreshApp),
    ("Remove App",                              .removeApp),
    ("Remove App Extensions",                   .removeAppExtensions),
    ("Remove Backup Data",                      .removeBackupData),
    ("Resign App",                              .resignApp),
    ("Restore App Data",                        .restoreAppData),
    ("Send App",                                .sendApp),
    ("Stage App",                               .stageApp),
    ("Stage Backup App",                        .stageBackupApp),
    ("Update App Certificate",                  .updateAppCertificate),
    ("User Customization",                      .userCustomization),
    ("Verify App",                              .verifyApp),
    ("Verify Certificate",                      .verifyCertificate),
    ("Create IPA",                              .createIPA),
]

private let standaloneStepToggles: [(name: String, step: StandaloneStep)] = [
    ("Sign In",                                 .signIn),
    ("Background Refresh Apps",                 .backgroundRefreshApps),
    ("Clear App Cache",                         .clearAppCache),
    ("Enable JIT",                              .enableJIT),
    ("Sync App IDs",                            .syncAppIDs),
    ("Fetch Source",                            .fetchSource),
    ("Schedule Expiration Warning",             .scheduleExpirationWarningNotification),
]

struct OperationsLoggingControlView: View {
    @ObservedObject private var viewModel = OperationsLoggingViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Standalone Steps
                VStack(alignment: .leading, spacing: 8) {
                    Text("STANDALONE STEPS")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.6))
                        .padding(.horizontal, 16)
                    
                    VStack(spacing: 0) {
                        ForEach(Array(standaloneStepToggles.enumerated()), id: \.element.name) { index, entry in
                            if index > 0 {
                                divider
                            }
                            stepToggle(entry.name, step: entry.step)
                        }
                    }
                    .background(Color.settingsRowBackground)
                    .cornerRadius(14)
                }
                
                // Pipeline Steps
                VStack(alignment: .leading, spacing: 8) {
                    Text("PIPELINE STEPS")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.6))
                        .padding(.horizontal, 16)
                    
                    VStack(spacing: 0) {
                        ForEach(Array(pipelineStepToggles.enumerated()), id: \.element.name) { index, entry in
                            if index > 0 {
                                divider
                            }
                            stepToggle(entry.name, step: entry.step)
                        }
                    }
                    .background(Color.settingsRowBackground)
                    .cornerRadius(14)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
        .background(Color(uiColor: .settingsBackground).ignoresSafeArea())
        .navigationTitle("操作日志")
        #if !os(tvOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
    }

    private func stepToggle(_ title: String, step: some OperationStep) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Toggle("", isOn: Binding(
                get: { OperationsLoggingControl.isStepLoggingEnabled(for: step) },
                set: { value in
                    OperationsLoggingControl.setStepLoggingEnabled(for: step, value: value)
                    viewModel.refresh()
                }
            ))
            .labelsHidden()
            .tint(.green)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(minHeight: 50)
    }
    
    private var divider: some View {
        Rectangle()
            .fill(Color.settingsDivider)
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }
}

private final class OperationsLoggingViewModel: ObservableObject {
    func refresh() {
        objectWillChange.send()
    }
}

// MARK: - 实时日志

struct LiveLogView: View {

    @State private var entries: [LogBuffer.Entry] = []
    @State private var onlyErrors: Bool = false
    @State private var paused: Bool = false
    @State private var copied: Bool = false

    private let timer = Timer.publish(every: 0.6, on: .main, in: .common).autoconnect()

    private static let stampFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f
    }()

    private var filtered: [LogBuffer.Entry] {
        if !onlyErrors { return entries }
        return entries.filter { entry in
            let t = entry.text.lowercased()
            if entry.level == "E" { return true }
            if t.contains("error") { return true }
            if t.contains("failed") { return true }
            if t.contains("错误") { return true }
            if t.contains("失败") { return true }
            return false
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            headerBar
            Divider().background(Color.white.opacity(0.12))
            listArea
            Divider().background(Color.white.opacity(0.12))
            footerBar
        }
        .background(Color.black.opacity(0.92).ignoresSafeArea())
        .navigationTitle("实时日志")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            entries = LogBuffer.shared.snapshot()
        }
    }

    private var headerBar: some View {
        HStack(spacing: 10) {
            Toggle(isOn: $onlyErrors) {
                Text(verbatim: "只看错误")
            }
            .toggleStyle(.switch)
            .labelsHidden()

            Text(verbatim: "只看错误")
                .font(.system(size: 13))
                .foregroundColor(Color.white.opacity(0.55))

            Spacer()

            Text(verbatim: "\(filtered.count) 条")
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.4))

            Text(verbatim: paused ? "继续" : "暂停")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(paused ? Color(red: 0.26, green: 0.91, blue: 0.82) : Color.white.opacity(0.75))
                .padding(.leading, 10)
                .contentShape(Rectangle())
                .onTapGesture {
                    paused.toggle()
                }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private var listArea: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 3) {
                    ForEach(filtered) { entry in
                        row(entry).id(entry.id)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .onReceive(timer) { _ in
                guard !paused else { return }
                entries = LogBuffer.shared.snapshot()
                if let last = filtered.last {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
    }

    private func row(_ entry: LogBuffer.Entry) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(verbatim: Self.stampFormatter.string(from: entry.time))
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.28))
                .frame(width: 76, alignment: .leading)

            Text(verbatim: entry.text)
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(color(for: entry))
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
        }
    }

    private var footerBar: some View {
        HStack(spacing: 20) {
            Text(verbatim: copied ? "已复制" : "复制全部")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color(red: 0.26, green: 0.91, blue: 0.82))
                .contentShape(Rectangle())
                .onTapGesture {
                    UIPasteboard.general.string = LogBuffer.shared.dump()
                    copied = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                        copied = false
                    }
                }

            Text(verbatim: "清空")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color.red.opacity(0.85))
                .contentShape(Rectangle())
                .onTapGesture {
                    LogBuffer.shared.clear()
                    entries = []
                }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func color(for entry: LogBuffer.Entry) -> Color {
        let t = entry.text.lowercased()
        if entry.level == "E" || t.contains("error") || t.contains("failed")
            || t.contains("错误") || t.contains("失败") {
            return Color(red: 0.98, green: 0.42, blue: 0.38)
        }
        if t.contains("warn") || t.contains("警告") {
            return Color(red: 0.94, green: 0.72, blue: 0.29)
        }
        if entry.level == "V" {
            return Color.white.opacity(0.42)
        }
        return Color.white.opacity(0.78)
    }
}
