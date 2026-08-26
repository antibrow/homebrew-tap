cask "antibrow" do
  arch arm: "arm64", intel: "x64"

  version "1.11.0"
  sha256 arm:   "3e156269258502697c8318efdd5613e0b69b0eb09574d8ee4b699b77d8bd0039",
         intel: "cbe3766e2d7815e10fd64811602993ddf31f337fb53280e9e19c840767a86d6c"

  url "https://download.antibrow.com/desktop/AntiBrow-#{version}-#{arch}.dmg"
  name "AntiBrow"
  desc "Antidetect browser with a patched Chromium kernel and an automation API"
  homepage "https://antibrow.com/"

  livecheck do
    url "https://download.antibrow.com/desktop/latest-mac.yml"
    strategy :electron_builder
  end

  auto_updates true
  depends_on macos: :big_sur

  app "AntiBrow.app"

  zap trash: [
    "~/Library/Application Support/anti-detect-desktop",
    "~/Library/Caches/anti-detect-desktop-updater",
    "~/Library/Caches/com.antibrow.desktop",
    "~/Library/Caches/com.antibrow.desktop.ShipIt",
    "~/Library/HTTPStorages/com.antibrow.desktop",
    "~/Library/Preferences/com.antibrow.desktop.plist",
    "~/Library/Saved Application State/com.antibrow.desktop.savedState",
  ]
end
