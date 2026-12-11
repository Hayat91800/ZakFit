import SwiftUI

/// Anneau de progression des calories : le total au centre, l'arc orange = part de l'objectif atteinte.
struct CalorieRing: View {

    let valeur: Int
    /// 0 = vide, 1 = objectif atteint (au-delà de 1, l'anneau reste plein).
    let progression: Double
    var taille: CGFloat = 116

    private let epaisseur: CGFloat = 13

    var body: some View {
        ZStack {
            Circle()
                .stroke(AppColor.dataTrack, lineWidth: epaisseur)
                .padding(epaisseur / 2)

            Circle()
                .trim(from: 0, to: min(max(progression, 0), 1))
                .stroke(AppColor.dataConsumed,
                        style: StrokeStyle(lineWidth: epaisseur, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .padding(epaisseur / 2)
                .animation(.easeOut(duration: 0.6), value: progression)

            VStack(spacing: 0) {
                Text(valeur.enMilliers)
                    .font(AppFont.numberMedium)
                    .foregroundStyle(AppColor.textPrimary)
                Text("kcal")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary)
            }
        }
        .frame(width: taille, height: taille)
    }
}

#Preview("Anneaux") {
    HStack(spacing: AppSpacing.s16) {
        CalorieRing(valeur: 0, progression: 0)
        CalorieRing(valeur: 1420, progression: 0.71)
        CalorieRing(valeur: 2300, progression: 1.15)
    }
    .padding()
    .background(AppColor.bgApp)
}
