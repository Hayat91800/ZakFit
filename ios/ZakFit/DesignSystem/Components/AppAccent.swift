//
//  AppAccent.swift
//  ZakFit
//
//  Created by apprenant144 on 27/11/2026.
//

import SwiftUI

enum AppAccent {
    case brand, teal, indigo, neutral

    var fond: Color {
        switch self {
        case .brand:   return AppColor.bgBrandSubtle
        case .teal:    return AppColor.bgTealSubtle
        case .indigo:  return AppColor.bgInfoSubtle
        case .neutral: return AppColor.bgMuted
        }
    }

    var icone: Color {
        switch self {
        case .brand:   return AppColor.iconBrand
        case .teal:    return AppColor.iconTeal
        case .indigo:  return AppColor.iconInfo
        case .neutral: return AppColor.iconSecondary
        }
    }

    var donnee: Color {
        switch self {
        case .brand:   return AppColor.dataConsumed
        case .teal:    return AppColor.dataCarbs
        case .indigo:  return AppColor.dataFat
        case .neutral: return AppColor.dataBurned
        }
    }
}
