//
//  LoadifyViewport.swift
//  Loadify
//

import SwiftUI

struct LoadifyViewport<Content: View>: View {
    @ViewBuilder let content: (CGSize, EdgeInsets) -> Content

    var body: some View {
        GeometryReader { geometry in
            let insets = geometry.foldInsets
            let size = CGSize(
                width: max(0, geometry.size.width - insets.leading - insets.trailing),
                height: max(0, geometry.size.height - insets.top - insets.bottom)
            )
            content(size, insets)
                .frame(width: size.width, height: size.height)
                .padding(insets)
        }
        .background(LoadifyColors.appBackground.ignoresSafeArea())
    }
}

extension GeometryProxy {
    // SwiftUI reports the fold in local, layout-direction-aware coordinates.
    var foldInsets: EdgeInsets {
        guard #available(iOS 27.1, *),
              let region = reservedRegions(kind: .division).first else {
            return EdgeInsets()
        }

        let fold = region.frame
        if fold.height >= fold.width {
            let leading = max(0, fold.minX)
            let trailing = max(0, size.width - fold.maxX)
            if leading >= trailing {
                return EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: size.width - leading)
            }
            return EdgeInsets(top: 0, leading: size.width - trailing, bottom: 0, trailing: 0)
        }

        let top = max(0, fold.minY)
        let bottom = max(0, size.height - fold.maxY)
        if bottom >= top {
            return EdgeInsets(top: size.height - bottom, leading: 0, bottom: 0, trailing: 0)
        }
        return EdgeInsets(top: 0, leading: 0, bottom: size.height - top, trailing: 0)
    }
}
