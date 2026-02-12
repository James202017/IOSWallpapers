import SwiftUI

/// Экран генератора обоев
struct GeneratorView: View {
    @StateObject private var viewModel = GeneratorViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Preview Area
                    previewArea
                    
                    // Prompt Input
                    promptInput
                    
                    // Style Selection
                    styleSelection
                    
                    // Options
                    optionsSection
                    
                    // Generate Button
                    generateButton
                }
                .padding()
            }
            .navigationTitle("Generate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $viewModel.showPaywall) {
                PaywallView()
            }
            .sheet(isPresented: $viewModel.showResult) {
                if let job = viewModel.currentJob {
                    GenerationResultView(job: job)
                }
            }
        }
    }
    
    // MARK: - Preview Area
    
    private var previewArea: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [.purple.opacity(0.3), .blue.opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 300)
            
            if viewModel.isGenerating {
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Generating...")
                        .font(.headline)
                    ProgressView(value: viewModel.progress)
                        .frame(width: 200)
                    Text("\(Int(viewModel.progress * 100))%")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 60))
                        .foregroundColor(.purple)
                    Text("Your wallpaper will appear here")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    // MARK: - Prompt Input
    
    private var promptInput: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Describe your wallpaper")
                .font(.headline)
            
            TextField("A beautiful sunset over mountains...", text: $viewModel.prompt)
                .textFieldStyle(.roundedBorder)
                .disabled(viewModel.isGenerating)
                .autocorrectionDisabled()
        }
    }
    
    // MARK: - Style Selection
    
    private var styleSelection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Style")
                .font(.headline)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.styles) { style in
                        StyleButton(
                            style: style,
                            isSelected: viewModel.selectedStyle.id == style.id
                        ) {
                            viewModel.selectedStyle = style
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Options Section
    
    private var optionsSection: some View {
        VStack(spacing: 16) {
            // Aspect Ratio
            HStack {
                Text("Aspect Ratio")
                    .font(.headline)
                Spacer()
                Picker("Aspect Ratio", selection: $viewModel.selectedAspectRatio) {
                    ForEach(AspectRatio.allCases, id: \.self) { ratio in
                        Text(ratio.displayName).tag(ratio)
                    }
                }
                .pickerStyle(.menu)
            }
            
            // Quality
            HStack {
                Text("Quality")
                    .font(.headline)
                Spacer()
                Picker("Quality", selection: $viewModel.selectedQuality) {
                    ForEach(GenerationQuality.allCases, id: \.self) { quality in
                        Text(quality.displayName).tag(quality)
                    }
                }
                .pickerStyle(.menu)
            }
            
            // Animated Toggle
            Toggle("Generate Animated", isOn: $viewModel.isAnimated)
                .font(.headline)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Generate Button
    
    private var generateButton: some View {
        Button {
            Task {
                await viewModel.generate()
            }
        } label: {
            HStack {
                if viewModel.isGenerating {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "wand.and.stars")
                }
                Text(viewModel.isGenerating ? "Generating..." : "Generate")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(viewModel.canGenerate ? Color.accentColor : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!viewModel.canGenerate || viewModel.isGenerating)
    }
}

// MARK: - Style Button

struct StyleButton: View {
    let style: WallpaperStyle
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: style.icon)
                    .font(.title2)
                Text(style.name)
                    .font(.caption)
                    .lineLimit(1)
            }
            .frame(width: 80, height: 80)
            .background(isSelected ? Color.accentColor : Color(.tertiarySystemBackground))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
    }
}

// MARK: - Generation Result View

struct GenerationResultView: View {
    let job: GenerationJob
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = GeneratorViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Result Image
                    AsyncImage(url: URL(string: job.resultURL ?? "")) { phase in
                        switch phase {
                        case .empty:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .aspectRatio(9/16, contentMode: .fit)
                                .overlay { ProgressView() }
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .cornerRadius(16)
                        case .failure:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .aspectRatio(9/16, contentMode: .fit)
                                .overlay {
                                    Image(systemName: "exclamationmark.triangle")
                                        .foregroundColor(.red)
                                }
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(maxHeight: 400)
                    
                    // Info
                    VStack(alignment: .leading, spacing: 8) {
                        Text(job.prompt)
                            .font(.headline)
                        HStack {
                            Label(job.style.name, systemImage: job.style.icon)
                            Spacer()
                            Label(job.aspectRatio.displayName, systemImage: "aspectratio")
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                    
                    // Actions
                    VStack(spacing: 12) {
                        Button {
                            Task {
                                await viewModel.saveToPhotos()
                            }
                        } label: {
                            Label("Save to Photos", systemImage: "square.and.arrow.down")
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.accentColor)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        
                        Button {
                            viewModel.addToFavorites()
                        } label: {
                            Label("Add to Favorites", systemImage: "heart")
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color(.secondarySystemBackground))
                                .foregroundColor(.primary)
                                .cornerRadius(10)
                        }
                    }
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: 8) {
                        Text("How to Set Wallpaper")
                            .font(.headline)
                        Text(viewModel.getInstructions())
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(10)
                    }
                }
                .padding()
            }
            .navigationTitle("Your Wallpaper")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            viewModel.currentJob = job
        }
    }
}

#Preview {
    GeneratorView()
}
