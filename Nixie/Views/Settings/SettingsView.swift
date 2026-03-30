import SwiftUI

struct SettingsView: View {
    @State private var vm = SettingsViewModel()
    @Environment(WakeWordService.self) var wakeWord
    @Environment(\.colorScheme) var scheme

    var body: some View {
        Form {
            // MARK: - Connection

            Section {
                LabeledContent("Base URL") {
                    TextField("http://100.x.x.x:42617", text: $vm.zeroClawBaseURL)
                        .multilineTextAlignment(.trailing)
                        .autocorrectionDisabled()
                        .autocapitalization(.none)
                        .keyboardType(.URL)
                }

                LabeledContent("Bearer Token") {
                    SecureField("••••••••", text: $vm.bearerToken)
                        .multilineTextAlignment(.trailing)
                        .autocorrectionDisabled()
                        .onChange(of: vm.bearerToken) { _, _ in vm.saveSecrets() }
                }

                // Test connection
                HStack {
                    Button {
                        Task { await vm.testConnection() }
                    } label: {
                        Label("Test Connection", systemImage: "antenna.radiowaves.left.and.right")
                    }
                    .disabled(vm.connectionTestState == .testing)

                    Spacer()

                    switch vm.connectionTestState {
                    case .idle: EmptyView()
                    case .testing:
                        ProgressView().scaleEffect(0.7)
                    case .success(let msg):
                        Text(msg)
                            .font(NixieFont.caption)
                            .foregroundStyle(.statusOnline)
                    case .failure(let msg):
                        Text(msg)
                            .font(NixieFont.caption)
                            .foregroundStyle(.statusOffline)
                    }
                }
            } header: {
                Text("Connection")
            }

            // MARK: - SSH

            Section {
                LabeledContent("Host") {
                    TextField("192.168.1.x", text: $vm.sshHost)
                        .multilineTextAlignment(.trailing)
                        .autocorrectionDisabled()
                        .autocapitalization(.none)
                        .keyboardType(.URL)
                }
                LabeledContent("Port") {
                    TextField("22", text: $vm.sshPort)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.numberPad)
                }
                LabeledContent("Username") {
                    TextField("nixieduck", text: $vm.sshUsername)
                        .multilineTextAlignment(.trailing)
                        .autocorrectionDisabled()
                        .autocapitalization(.none)
                }
                Picker("Auth Method", selection: $vm.sshAuthMethod) {
                    ForEach(SSHAuthMethod.allCases, id: \.self) { method in
                        Text(method.label).tag(method)
                    }
                }
                if vm.sshAuthMethod == .password {
                    LabeledContent("Password") {
                        SecureField("••••••••", text: $vm.sshPassword)
                            .multilineTextAlignment(.trailing)
                            .onChange(of: vm.sshPassword) { _, _ in vm.saveSecrets() }
                    }
                } else {
                    Text("Add your private key in the SSH Private Key field below.")
                        .font(NixieFont.caption)
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("SSH")
            }

            // MARK: - Voice

            Section {
                Toggle("Wake Word Detection", isOn: $vm.wakeWordEnabled)
                    .tint(.nixieAccent)
                    .onChange(of: vm.wakeWordEnabled) { _, enabled in
                        if enabled { wakeWord.start() } else { wakeWord.stop() }
                    }

                Toggle("TTS Playback", isOn: $vm.ttsEnabled)
                    .tint(.nixieAccent)
            } header: {
                Text("Voice")
            } footer: {
                Text("Wake word detection uses on-device speech recognition. Say \"Nixie\" followed by your request from any screen.")
            }

            // MARK: - Appearance

            Section {
                Toggle("Hide Mini Orb", isOn: $vm.miniOrbHidden)
                    .tint(.nixieAccent)

                HStack {
                    Text("Theme")
                    Spacer()
                    Text("Follows System")
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Appearance")
            }

            // MARK: - About

            Section {
                LabeledContent("Version") {
                    Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                        .foregroundStyle(.secondary)
                }
                LabeledContent("Build") {
                    Text(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                        .foregroundStyle(.secondary)
                }
                Text("Created by a super genius who prefers to remain mysterious, sir.")
                    .font(NixieFont.caption)
                    .foregroundStyle(.secondary)
            } header: {
                Text("About")
            }
        }
        .scrollContentBackground(.hidden)
        .background(scheme == .dark ? Color.darkBackground : Color.lightBackground)
        .tint(.nixieAccent)
        .onAppear { vm.loadSecrets() }
    }
}
