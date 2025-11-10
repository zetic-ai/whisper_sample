import Foundation
import ZeticMLange
import ext
import Combine

class Whisper: AsyncFeature<WhisperInput, WhisperOutput> {
    let encoder: WhisperEncoder = WhisperEncoder()
    let decoder: WhisperDecoder = WhisperDecoder()
    let wrapper: WhisperWrapper = WhisperWrapper(Bundle.main.path(forResource: "vocab", ofType: "json")!)
    
    var audioRecorder: WhisperAudioRecorder = WhisperAudioRecorder()
    
    @Published var isReady: Bool = false
    @Published var isProcessing: Bool = false
    @Published private(set) var result: String = "Initializing..."
    
    override init(label: String) {
        super.init(label: label)
        initialize()
    }
    
    private func initialize() {
        DispatchQueue.global(qos: .userInitiated).async {
            Thread.sleep(forTimeInterval: 1.0)
            DispatchQueue.main.async {
                self.isReady = true
                self.result = "Ready to listen."
            }
        }
    }
    
    override func process(input: WhisperInput) -> WhisperOutput {
        let features = wrapper.process(input.audio)
        let outputs = encoder.process(features)
        let generatedIds = decoder.process(outputs)
        let text = wrapper.decodeToken(generatedIds, true)
        return WhisperOutput(text: text)
    }
    
    override func handleOutput(_ output: WhisperOutput) {
        self.result = output.text
        self.isProcessing = false
    }
    
    func startRecording() {
        guard !isProcessing && isReady else { return }
        
        isProcessing = true
        result = "Recording..."
        
        audioRecorder.startRecording { audio in
            DispatchQueue.main.async {
                self.result = "Processing..."
            }
            self.run(with: WhisperInput(audio: audio))
        }
    }
    
    func stopRecording() {
        audioRecorder.stopRecording()
    }
}

struct WhisperInput: AsyncFeatureInput {
    let audio: [Float]
}

struct WhisperOutput: AsyncFeatureOutput {
    let text: String
}
