//
//  ToastView.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

struct ToastView: View {

    let message: String
    var symbole: String = "checkmark.circle.fill"

    var body: some View {
        HStack(spacing: AppSpacing.s8) {
            Image(systemName: symbole)
                .foregroundStyle(AppColor.stateSuccess)
            Text(message)
                .font(AppFont.subheadSemibold)
                .foregroundStyle(AppColor.textInverse)
        }
        .padding(.horizontal, AppSpacing.s16)
        .padding(.vertical, AppSpacing.s12)
        .background(AppColor.bgInverse, in: RoundedRectangle(cornerRadius: AppRadius.md))
    }
}

#Preview("Toast") {
    ToastView(message: "Repas ajouté à votre journée")
        .padding()
        .background(AppColor.bgApp)
}
