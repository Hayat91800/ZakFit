import SwiftUI

struct FlowLayout: Layout {
    var espacement: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let largeurMax = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var hauteurLigne: CGFloat = 0
        var largeurUtilisee: CGFloat = 0
        for sousVue in subviews {
            let taille = sousVue.sizeThatFits(.unspecified)
            if x + taille.width > largeurMax, x > 0 {
                x = 0
                y += hauteurLigne + espacement
                hauteurLigne = 0
            }
            x += taille.width + espacement
            hauteurLigne = max(hauteurLigne, taille.height)
            largeurUtilisee = max(largeurUtilisee, x - espacement)
        }
        return CGSize(width: largeurUtilisee, height: y + hauteurLigne)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var hauteurLigne: CGFloat = 0
        for sousVue in subviews {
            let taille = sousVue.sizeThatFits(.unspecified)
            if x + taille.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += hauteurLigne + espacement
                hauteurLigne = 0
            }
            sousVue.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(taille))
            x += taille.width + espacement
            hauteurLigne = max(hauteurLigne, taille.height)
        }
    }
}
