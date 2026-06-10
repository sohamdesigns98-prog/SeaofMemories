//
//  AppTopBar.swift
//  SeaMemories
//
//  Consistent top navigation row — back / links / icons aligned like note reading.
//

import SwiftUI

struct AppTopBar<Leading: View, Trailing: View>: View {
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack {
            leading()
            Spacer()
            trailing()
        }
        .appTopBarChrome()
    }
}

extension View {
    func appTopBarChrome() -> some View {
        padding(.horizontal, AppLayout.topBarHorizontalPadding)
            .padding(.top, AppLayout.topBarTopPadding)
    }
}
