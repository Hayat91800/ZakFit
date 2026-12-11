import SwiftUI

struct ChoixDateSheet: View {
    let titre: String
    @Binding var date: Date
    var plage: PartialRangeThrough<Date> = ...Date.now
    var boutonTitre: String = "Aller à cette date"
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: AppSpacing.s16) {
            Text(titre)
                .font(AppFont.title3)
                .foregroundStyle(AppColor.textPrimary)
                .padding(.top, AppSpacing.s20)
            DatePicker("", selection: $date, in: plage, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(AppColor.bgBrand)
                .environment(\.locale, Locale(identifier: "fr_FR"))
            AppButton(titre: boutonTitre) { dismiss() }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, AppSpacing.s20)
        .background(AppColor.bgApp)
        .presentationDetents([.large])
    }
}
