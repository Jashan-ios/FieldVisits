import SwiftUI

struct OfflineBanner: View {
    var body: some View {
        Label("Offline · Visits are saved on this phone.", systemImage: "wifi.slash")
            .font(.footnote.weight(.medium))
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(.orange.opacity(0.15))
    }
}
