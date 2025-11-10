import SwiftUI
import ZeticMLange
import ext

struct WhisperView: View {
    @StateObject private var whisper = Whisper(label: "whisper")
    
    var body: some View {
        ZStack {
            Color.clear.ignoresSafeArea()
            
            VStack {
                Spacer()
                
                Text(whisper.result)
                    .font(.system(size: 22))
                    .padding(.bottom, 20)
                
                Spacer()
                
                Button(action: {
                    whisper.startRecording()
                }, label: {
                    Text("Record")
                        .padding()
                })
                .padding(.bottom, 50)
                .disabled(!whisper.isReady || whisper.isProcessing)
            }
            
            if !whisper.isReady || whisper.isProcessing {
                VStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(0.8)
                        .padding(.top, 12)
                    Spacer()
                }
                .transition(.opacity)
            }
        }
        .onDisappear {
            whisper.waitForPendingOperations {
                whisper.stopRecording()
            }
        }
    }
}
