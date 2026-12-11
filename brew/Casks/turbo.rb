cask "turbo" do
  version "0.1.9"
  sha256 "8c428a4005adcc41982ed519e138313438962d008f4285024384aa8c29f041ee"

  url "https://github.com/jamieweavis/turbo/releases/download/v#{version}/Turbo-#{version}-macos-arm64.dmg"
  name "Turbo"
  desc "Menu bar app with a launcher, window management, hyper key and clipboard history"
  homepage "https://github.com/jamieweavis/turbo"

  depends_on arch: :arm64

  app "Turbo.app"
end
