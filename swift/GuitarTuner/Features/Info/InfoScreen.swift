import SwiftUI

enum InfoKind { case about, privacy, terms }

/// Static screens linked from Settings → About.
struct InfoScreen: View {
  let kind: InfoKind

  var body: some View {
    if kind == .about {
      AboutList()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
    } else {
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        switch kind {
        case .about: EmptyView()
        case .privacy:
          legal(
            tagline: "settingsPrivacyTagline",
            sections: ["Data", "Infra", "Analytics", "Permissions", "Sharing", "Notice"], prefix: "settingsPrivacy")
        case .terms:
          legal(
            tagline: "settingsTermsTagline",
            sections: ["Acceptance", "Responsibilities", "Account", "Disclaimer", "Ip", "Liability", "Notice"],
            prefix: "settingsTerms")
        }
      }
      .frame(maxWidth: 640, alignment: .leading)
      .frame(maxWidth: .infinity)
      .padding(.horizontal, 24)
      .padding(.vertical, 8)
    }
    .navigationTitle(title)
    .navigationBarTitleDisplayMode(.large)
    }
  }

  private var title: String {
    switch kind {
    case .about: L("settingsAboutApp")
    case .privacy: L("settingsPrivacyPolicy")
    case .terms: L("settingsTermsOfUse")
    }
  }

  @ViewBuilder private func legal(tagline: String, sections: [String], prefix: String) -> some View {
    Text(L(tagline)).font(.title3).foregroundStyle(.secondary)
    ForEach(sections, id: \.self) { section in
      VStack(alignment: .leading, spacing: 6) {
        Text(L("\(prefix)\(section)Title")).font(.headline)
        Text(L("\(prefix)\(section)Body")).foregroundStyle(.secondary)
      }
    }
  }
}

/// The About screen, laid out like the Wallet app's About: an icon header, a version row,
/// feature rows, the data note, and the developer links.
private struct AboutList: View {
  var body: some View {
    List {
      Section {
        VStack(spacing: 10) {
          Image("AppIconImage")
            .resizable()
            .frame(width: 84, height: 84)
            .clipShape(.rect(cornerRadius: 19))
            .accessibilityHidden(true)
          Text(L("appTitle")).font(.title2.bold())
          Text(L("settingsAboutTagline")).multilineTextAlignment(.center).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .listRowBackground(Color.clear)
      }
      Section {
        LabeledContent(L("settingsAboutVersionLabel"), value: version)
      }
      Section(L("settingsAboutFeaturesHeading")) {
        Label(L("settingsAboutBulletAuto"), systemImage: "waveform")
        Label(L("settingsAboutBulletManual"), systemImage: "hand.tap")
        Label(L("settingsAboutBulletStrings"), systemImage: "music.note")
      }
      Section(L("settingsAboutDataHeading")) {
        Text(L("settingsAboutDataBody"))
      }
      Section(L("settingsAboutDeveloperHeading")) {
        Link(L("settingsAboutDeveloperGithub"), destination: URL(string: "https://github.com/danny270793")!)
        Link(L("settingsAboutDeveloperWebsite"), destination: URL(string: "https://danny270793.github.io/")!)
        Link(L("settingsAboutDeveloperYoutube"), destination: URL(string: "https://www.youtube.com/channel/UC5MAQWU2s2VESTXaUo-ysgg")!)
        Link(L("settingsAboutDeveloperLinkedin"), destination: URL(string: "https://www.linkedin.com/in/danny270793/")!)
      }
    }
  }

  private var version: String {
    let info = Bundle.main.infoDictionary
    let short = info?["CFBundleShortVersionString"] as? String ?? ""
    let build = info?["CFBundleVersion"] as? String ?? ""
    return "\(short) (\(build))"
  }
}
