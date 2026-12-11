import SwiftUI

/// Champ de date (date de naissance, aller à une date…), même apparence que FormField.
struct DateField: View {

    let libelle: String
    @Binding var date: Date
    var plage: PartialRangeThrough<Date> = ...Date.now

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(libelle)
                .font(AppFont.footnoteSemibold)
                .foregroundStyle(AppColor.textSecondary)

            HStack {
                DatePicker("", selection: $date, in: plage, displayedComponents: .date)
                    .labelsHidden()
                    .environment(\.locale, Locale(identifier: "fr_FR"))
                Spacer()
            }
            .padding(.horizontal, AppSpacing.s16)
            .frame(height: 54)
            .background(AppColor.bgSurface, in: RoundedRectangle(cornerRadius: AppRadius.md))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .stroke(AppColor.borderStrong, lineWidth: 1)
            )
        }
    }
}

#Preview("Champ de date") {
    @Previewable @State var date = Date.now

    DateField(libelle: "Date de naissance", date: $date)
        .padding()
        .background(AppColor.bgApp)
}
