//
//  AvatarView.swift
//  OpenParliament
//

import SwiftUI

/// Photo placeholder. No images ship with the app, so a member is shown by
/// their initials on a neutral disc — or a generic glyph when none are given.
struct AvatarView: View {
    var size: CGFloat = 40
    var initials: String? = nil

    var body: some View {
        Circle()
            .fill(Color(uiColor: .tertiarySystemFill))
            .frame(width: size, height: size)
            .overlay {
                if let initials, !initials.isEmpty {
                    Text(initials)
                        .font(.system(size: size * 0.36, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: size * 0.42))
                        .foregroundStyle(.secondary)
                }
            }
            .overlay {
                Circle().strokeBorder(Theme.hairline, lineWidth: 0.5)
            }
            .accessibilityHidden(true)
    }
}

extension AvatarView {
    init(mp: MP, size: CGFloat = 40) {
        self.init(size: size, initials: mp.initials)
    }
}

#Preview {
    HStack(spacing: 16) {
        AvatarView(size: 32)
        AvatarView(size: 40, initials: "AR")
        AvatarView(mp: SampleData.mps[2], size: 64)
    }
    .padding()
}
