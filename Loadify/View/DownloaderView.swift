//
//  DownloaderView.swift
//  Loadify
//
//  Created by Vishweshwaran on 2023-11-22.
//

import SwiftUI
import LoadifyEngine

struct DownloaderView: View {
    
    let response: LoadifyResponse
    @State private var viewModel = DownloaderViewModel()
    private let previewMinHeight: CGFloat = 188
    
    var body: some View {
        LoadifyViewport { size, fold in
            let usesPaneWordmark = fold.leading > 0 || fold.trailing > 0
            // Leave room for the preview, footer and stack spacing when the window is short.
            let minimumHeight = previewMinHeight + Loadify.controlHeight + 76
            let contentHeight = max(size.height, minimumHeight + (usesPaneWordmark ? LoadifyWordmark.height : 0))
            ScrollView {
                VStack {
                    if usesPaneWordmark {
                        LoadifyWordmark()
                    }

                    Spacer()
                        .frame(height: size.height * 0.032)

                    Spacer()
                    
                    preview
                        .padding(.horizontal, 26)
                    
                    Spacer()
                    
                    footerView
                        .padding(.horizontal, 26)
                }
                .frame(maxWidth: .infinity)
                .frame(height: contentHeight)
            }
            .scrollBounceBehavior(.basedOnSize)
            .toolbar {
                LoadifyNavigationBar(showsWordmark: !usesPaneWordmark)
            }
            .showAlert(item: $viewModel.downloadError) {
                AlertUI(
                    title: $0.localizedDescription,
                    subtitle: LoadifyTexts.tryAgain.randomElement()
                )
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .permissionAlert(isPresented: $viewModel.showSettingsAlert)
    }
    
    private var preview: some View {
        ImageView(
            urlString: response.video.thumbnail ?? response.video.url,
            platformType: response.platform,
            fileSize: response.video.size,
            shouldGenerateThumbnail: response.video.thumbnail == nil
        ) {
            thumbnail(LoadifyAssets.notFound)
        } image: {
            thumbnail($0)
        } onLoading: {
            ProgressView()
                .frame(minHeight: previewMinHeight)
        }
    }

    private func thumbnail(_ image: Image) -> some View {
        image
            .resizable()
            .frame(minHeight: previewMinHeight)
            .scaledToFit()
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
    
    private var footerView: some View {
        VStack(spacing: 16) {
            Group {
                if response.platform != .twitter {
                    downloadButton(for: viewModel.downloadStatus)
                } else {
                    Button(action: {}) {
                        HStack(alignment: .center) {
                            Image(systemName: "hammer")
                                .font(.system(size: 16))
                            Text("Twitter work in progress...")
                        }
                    }
                    .buttonStyle(CustomButtonStyle(buttonColor: LoadifyColors.errorRed))
                    .disabled(true)
                }
            }
            .frame(height: Loadify.controlHeight)
            
            MadeWithSwiftLabel()
        }
    }
    
    @ViewBuilder
    private func downloadButton(for status: DownloadStatus) -> some View {
        switch status {
        case .none, .failed:
            DownloadButton(
                viewModel.errorMessage ?? "Download",
                progress: $viewModel.progress,
                showLoader: viewModel.showLoader,
                downloadFailed: viewModel.errorMessage != nil
            ) {
                Task {
                    await didTapDownload()
                }
            }
        case .downloaded:
            Button("Downloaded", systemImage: "checkmark") { }
                .buttonStyle(CustomButtonStyle(buttonColor: LoadifyColors.successGreen))
                .disabled(true)
        }
    }
    
    private func didTapDownload() async {
        await viewModel.downloadVideo(url: response.video.url)
    }
}

#Preview {
    NavigationStack {
        DownloaderView(response: LoadifyResponse.mockTwitter)
    }
}
