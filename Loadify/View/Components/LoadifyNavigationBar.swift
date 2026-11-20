//
//  NavigationBar.swift
//  Loadify
//
//  Created by Vishweshwaran on 2023-11-23.
//

import SwiftUI

struct LoadifyNavigationBar: ToolbarContent {
    
    @Environment(\.dismiss) var dismiss

    var showsWordmark = true
    
    var body: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Back", systemImage: "chevron.backward") {
                dismiss()
            }
            .labelStyle(.iconOnly)
            .font(.body.weight(.bold))
            .tint(LoadifyColors.blueAccent)
        }
        
        if showsWordmark {
            ToolbarItem(placement: .principal) {
                LoadifyWordmark()
            }
        }
    }
}

struct LoadifyWordmark: View {
    static let height: CGFloat = 38

    var body: some View {
        LoadifyAssets.loadifyHorizontal
            .resizable()
            .scaledToFit()
            .frame(height: Self.height)
            .accessibilityHidden(true)
    }
}

#Preview {
    NavigationView {
        Color.blue
            .frame(width: 100, height: 100)
            .toolbar {
                LoadifyNavigationBar()
            }
    }
    .preferredColorScheme(.dark)
}
