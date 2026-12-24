import SwiftUI

enum InfoKind { case about, privacy, terms }

/// Static screens linked from Settings → About.
struct InfoScreen: View {
  let kind: InfoKind

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        switch kind {
        case .about: AboutContent()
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

private struct AboutContent: View {
  var body: some View {
    VStack(spacing: 12) {
      Image("AppIconImage")
        .resizable()
        .frame(width: 88, height: 88)
        .clipShape(.rect(cornerRadius: 20, style: .continuous))
        .accessibilityHidden(true)
      Text(L("appTitle")).font(.title2.bold())
      Text(L("settingsAboutTagline")).multilineTextAlignment(.center).foregroundStyle(.secondary)
      Text("\(L("settingsAboutVersionLabel")) \(version)").font(.subheadline).foregroundStyle(.secondary)
    }
    .frame(maxWidth: .infinity)

    VStack(alignment: .leading, spacing: 12) {
      Text(L("settingsAboutFeaturesHeading")).font(.headline)
      bullet("waveform", L("settingsAboutBulletAuto"))
      bullet("hand.tap", L("settingsAboutBulletManual"))
      bullet("music.note", L("settingsAboutBulletStrings"))
    }
    VStack(alignment: .leading, spacing: 6) {
      Text(L("settingsAboutDataHeading")).font(.headline)
      Text(L("settingsAboutDataBody")).foregroundStyle(.secondary)
    }
    DeveloperSection()
  }

  private var version: String {
    let info = Bundle.main.infoDictionary
    let short = info?["CFBundleShortVersionString"] as? String ?? ""
    let build = info?["CFBundleVersion"] as? String ?? ""
    return "\(short) (\(build))"
  }

  private func bullet(_ symbol: String, _ text: String) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 12) {
      Image(systemName: symbol).foregroundStyle(.tint).frame(width: 28)
      Text(text).foregroundStyle(.secondary)
    }
  }
}

private struct DeveloperSection: View {
  private let links: [(symbol: String, key: String, url: String)] = [
    ("chevron.left.forwardslash.chevron.right", "settingsAboutDeveloperGithub", "https://github.com/danny270793"),
    ("globe", "settingsAboutDeveloperWebsite", "https://danny270793.github.io/"),
    ("play.rectangle", "settingsAboutDeveloperYoutube", "https://www.youtube.com/channel/UC5MAQWU2s2VESTXaUo-ysgg"),
    ("briefcase", "settingsAboutDeveloperLinkedin", "https://www.linkedin.com/in/danny270793/"),
  ]

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text(L("settingsAboutDeveloperHeading")).font(.headline)
      HStack(spacing: 16) {
        AsyncImage(url: URL(string: "https://github.com/danny270793.png?size=200")) { image in
          image.resizable().scaledToFill()
        } placeholder: {
          Color.secondary.opacity(0.2)
        }
        .frame(width: 64, height: 64)
        .clipShape(.circle)
        .accessibilityHidden(true)
        VStack(alignment: .leading, spacing: 2) {
          Text("Danny Vaca").font(.headline)
          if let mail = URL(string: "mailto:danny270793@icloud.com") {
            Link("danny270793@icloud.com", destination: mail)
          }
        }
      }
      ForEach(links, id: \.key) { link in
        if let url = URL(string: link.url) {
          Link(destination: url) {
            HStack(spacing: 16) {
              Image(systemName: link.symbol).foregroundStyle(.tint).frame(width: 28)
              VStack(alignment: .leading) {
                Text(L(link.key)).foregroundStyle(.primary)
                Text(link.url).font(.caption).foregroundStyle(.secondary).lineLimit(1)
              }
            }
          }
        }
      }
    }
  }
}
