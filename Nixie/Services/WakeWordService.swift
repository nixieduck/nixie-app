import Foundation
import Speech
import AVFoundation
import Observation

enum OrbState: Equatable {
    case idle
    case listening
    case processing
    case speaking
    case error
}

@Observable
final class WakeWordService: NSObject {
    static let shared = WakeWordService()

    var orbState: OrbState = .idle
    var isListeningForWakeWord: Bool = false
    var capturedText: String = ""
    var micLevel: Float = 0.0

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    private var lastSpeechDate: Date = Date()
    private var silenceTimer: Timer?
    private var captureMode: CaptureMode = .wakeWord

    var onUtteranceDetected: ((String) -> Void)?

    private enum CaptureMode {
        case wakeWord
        case capturing
    }

    private override init() {
        super.init()
    }

    // MARK: - Public API

    func start() {
        requestPermissions { [weak self] granted in
            guard granted else { return }
            DispatchQueue.main.async {
                self?.startListening()
            }
        }
    }

    func stop() {
        stopRecognition()
        orbState = .idle
        isListeningForWakeWord = false
    }

    func setOrbState(_ state: OrbState) {
        orbState = state
    }

    // MARK: - Permissions

    private func requestPermissions(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            guard authStatus == .authorized else {
                completion(false)
                return
            }
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                completion(granted)
            }
        }
    }

    // MARK: - Recognition Loop

    private func startListening() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: [.mixWithOthers, .allowBluetooth])
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            return
        }

        startRecognitionRequest()
        isListeningForWakeWord = true
    }

    private func startRecognitionRequest() {
        stopRecognition()

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let request = recognitionRequest else { return }
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = true
        request.taskHint = .dictation

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
            self?.updateMicLevel(buffer: buffer)
        }

        recognitionTask = speechRecognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }

            if let result = result {
                let text = result.bestTranscription.formattedString
                self.processTranscription(text)
            }

            if error != nil || result?.isFinal == true {
                // Restart recognition to keep it continuous
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.startRecognitionRequest()
                }
            }
        }

        audioEngine.prepare()
        try? audioEngine.start()
    }

    private func stopRecognition() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        silenceTimer?.invalidate()
    }

    // MARK: - Wake Word Detection

    private func processTranscription(_ text: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            switch self.captureMode {
            case .wakeWord:
                if text.lowercased().contains("nixie") {
                    self.wakeWordDetected(fullText: text)
                }
            case .capturing:
                self.capturedText = text
                self.lastSpeechDate = Date()
                self.resetSilenceTimer()
            }
        }
    }

    private func wakeWordDetected(fullText: String) {
        HapticManager.impact(.medium)
        orbState = .listening
        captureMode = .capturing
        capturedText = ""
        lastSpeechDate = Date()

        // Restart with clean slate to avoid including wake word in captured text
        startRecognitionRequest()
        resetSilenceTimer()
    }

    private func resetSilenceTimer() {
        silenceTimer?.invalidate()
        silenceTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { [weak self] _ in
            self?.silenceDetected()
        }
    }

    private func silenceDetected() {
        guard captureMode == .capturing, !capturedText.trimmingCharacters(in: .whitespaces).isEmpty else {
            // Nothing captured — go back to wake word mode
            captureMode = .wakeWord
            orbState = .idle
            return
        }

        let utterance = capturedText
        captureMode = .wakeWord
        capturedText = ""
        orbState = .processing

        onUtteranceDetected?(utterance)
    }

    // MARK: - Mic Level

    private func updateMicLevel(buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0] else { return }
        let frames = Int(buffer.frameLength)
        var rms: Float = 0
        for i in 0..<frames { rms += channelData[i] * channelData[i] }
        rms = sqrt(rms / Float(frames))
        DispatchQueue.main.async { self.micLevel = rms }
    }
}
