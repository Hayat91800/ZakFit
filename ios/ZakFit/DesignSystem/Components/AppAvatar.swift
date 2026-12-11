import SwiftUI

// Pastille ronde avec les initiales de l'utilisateur.
struct AppAvatar: View {

    let initiales: String
    var taille: CGFloat = 40

    var body: some View {
        Text(initiales)
            .font(AppFont.subheadSemibold)
            .foregroundStyle(AppColor.textBrand)
            .frame(width: taille, height: taille)
            .background(AppColor.bgBrandSubtle, in: Circle())
    }
}

#Preview("Avatar") {
    HStack(spacing: AppSpacing.s16) {
        AppAvatar(initiales: "CD")
        AppAvatar(initiales: "JM", taille: 56)
    }
    .padding()
    .background(AppColor.bgApp)
}
