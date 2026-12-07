cask "jaguars-academy-elite-inc" do
  version "1.0.0"
  sha256 "68f84bf27731c1b0ef7133baa186f0cd89e770305af29db59f7117174a27a3f1"

  url "https://github.com/mizterkewl/jaguarshq.com/releases/download/mac-v#{version}/Jaguars-Academy-Elite-Inc-#{version}.zip",
      verified: "github.com/mizterkewl/jaguarshq.com/"
  name "Jaguars Academy Elite Inc."
  desc "Team app for Jaguars Academy Elite: rosters, schedules, box scores, store and more"
  homepage "https://jaguarshq.com/"

  depends_on macos: ">= :monterey"

  app "Jaguars Academy Elite Inc.app"

  zap trash: [
    "~/Library/Caches/com.jaguarshq.teamhub",
    "~/Library/HTTPStorages/com.jaguarshq.teamhub",
    "~/Library/Preferences/com.jaguarshq.teamhub.plist",
    "~/Library/Saved Application State/com.jaguarshq.teamhub.savedState",
    "~/Library/WebKit/com.jaguarshq.teamhub",
  ]

  caveats <<~EOS
    This app is not notarized by Apple yet, so macOS will block it the first time.
    To open it: try to open the app once, then go to System Settings > Privacy & Security,
    scroll down and click "Open Anyway" next to Jaguars Academy Elite Inc.
  EOS
end
