//
//  ProfileView.swift
//  tickypack
//
//  Created by OnePack on 15/10/25.
//  Updated to TickyPack Social Phase 1 on 22/10/25.
//

import SwiftUI

struct ProfileView: View {
    // Toggle entre la vista compleja anterior y la Phase 1 simplificada
    @AppStorage("usePhase1Profile") private var usePhase1Profile = true
    
    var body: some View {
        if usePhase1Profile {
            ProfilePhase1View()
        } else {
            EnhancedSocialProfileView()
        }
    }
}

#Preview {
    ProfileView()
}
