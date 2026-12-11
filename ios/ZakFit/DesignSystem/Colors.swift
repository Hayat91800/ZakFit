//
//  Colors.swift
//  ZakFit
//

import SwiftUI

extension Color {
    init(hex: UInt32) {
        let rouge = Double((hex >> 16) & 0xFF) / 255
        let vert  = Double((hex >> 8) & 0xFF) / 255
        let bleu  = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: rouge, green: vert, blue: bleu, opacity: 1)
    }
}

enum AppColor {

    static let bgApp           = Color(hex: 0xFAF9F7)
    static let bgSurface       = Color(hex: 0xFFFFFF)
    static let bgSubtle        = Color(hex: 0xF4F2EF)
    static let bgMuted         = Color(hex: 0xEAE7E2)
    static let bgBrand         = Color(hex: 0xF26A00)
    static let bgBrandSubtle   = Color(hex: 0xFFF4EA)
    static let bgBrandPressed  = Color(hex: 0xD95C00)
    static let bgSuccessSubtle = Color(hex: 0xE7F6EE)
    static let bgWarningSubtle = Color(hex: 0xFFF5D9)
    static let bgErrorSubtle   = Color(hex: 0xFDECEA)
    static let bgInfoSubtle    = Color(hex: 0xECEEFC)
    static let bgTealSubtle    = Color(hex: 0xE3F5F3)
    static let bgInverse       = Color(hex: 0x2E2E2E)
    static let bgDisabled      = Color(hex: 0xEAE7E2)

    static let textPrimary   = Color(hex: 0x1D1D1D)
    static let textSecondary = Color(hex: 0x595959)
    static let textTertiary  = Color(hex: 0x6F6B64)
    static let textDisabled  = Color(hex: 0x9F9A91)
    static let textOnBrand   = Color(hex: 0xFFFFFF)
    static let textBrand     = Color(hex: 0xB84D00)
    static let textSuccess   = Color(hex: 0x137A49)
    static let textWarning   = Color(hex: 0x9A6400)
    static let textError     = Color(hex: 0xA8201A)
    static let textInfo      = Color(hex: 0x3B4AB8)
    static let textTeal      = Color(hex: 0x0E7468)
    static let textInverse   = Color(hex: 0xFFFFFF)

    static let borderDefault = Color(hex: 0xEAE7E2)
    static let borderStrong  = Color(hex: 0xDAD6CF)
    static let borderFocus   = Color(hex: 0xF26A00)
    static let borderError   = Color(hex: 0xD93025)

    static let iconPrimary   = Color(hex: 0x1D1D1D)
    static let iconSecondary = Color(hex: 0x6F6B64)
    static let iconBrand     = Color(hex: 0xF26A00)
    static let iconOnBrand   = Color(hex: 0xFFFFFF)
    static let iconSuccess   = Color(hex: 0x1F9D63)
    static let iconWarning   = Color(hex: 0xF2A100)
    static let iconError     = Color(hex: 0xD93025)
    static let iconInfo      = Color(hex: 0x5B6BE0)
    static let iconTeal      = Color(hex: 0x16A394)
    static let iconDisabled  = Color(hex: 0x9F9A91)

    static let stateSuccess = Color(hex: 0x1F9D63)
    static let stateWarning = Color(hex: 0xF2A100)
    static let stateError   = Color(hex: 0xD93025)

    static let dataProtein  = Color(hex: 0xF26A00)
    static let dataCarbs    = Color(hex: 0x16A394)
    static let dataFat      = Color(hex: 0x5B6BE0)
    static let dataConsumed = Color(hex: 0xF26A00)
    static let dataBurned   = Color(hex: 0x444444)
    static let dataTrack    = Color(hex: 0xEAE7E2)
    static let dataGoal     = Color(hex: 0xC2BDB4)
}

#Preview("Palette") {
    let couleurs: [(String, Color)] = [
        ("bgApp", AppColor.bgApp), ("bgSurface", AppColor.bgSurface),
        ("bgBrand", AppColor.bgBrand), ("bgBrandSubtle", AppColor.bgBrandSubtle),
        ("stateSuccess", AppColor.stateSuccess), ("stateWarning", AppColor.stateWarning),
        ("stateError", AppColor.stateError), ("dataCarbs", AppColor.dataCarbs),
        ("dataFat", AppColor.dataFat), ("dataBurned", AppColor.dataBurned)
    ]
    return ScrollView {
        VStack(spacing: 8) {
            ForEach(couleurs, id: \.0) { nom, couleur in
                HStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(couleur)
                        .frame(width: 56, height: 36)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppColor.borderStrong))
                    Text(nom).foregroundStyle(AppColor.textPrimary)
                    Spacer()
                }
            }
        }
        .padding()
    }
    .background(AppColor.bgApp)
}
