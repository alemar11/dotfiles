# Mac App Store apps

Install these by hand: each link opens the app's page, and the number after `id`
is its App Store ID. The App Store keeps them up to date.

- [Amphetamine](https://apps.apple.com/app/id937984704)
- [DevCleaner](https://apps.apple.com/app/id1388020431)
- [Dropover](https://apps.apple.com/app/id1355679052)
- [Enpass](https://apps.apple.com/app/id732710998)
- [Passepartout](https://apps.apple.com/app/id1433648537)
- [Speedtest](https://apps.apple.com/app/id1153157709)
- [Telegram](https://apps.apple.com/app/id747648890)
- [TestFlight](https://apps.apple.com/app/id899247664)
- [The Unarchiver](https://apps.apple.com/app/id425424353)
- [Transporter](https://apps.apple.com/app/id1450874784)
- [WhatsApp](https://apps.apple.com/app/id310633997)

List the ones missing from this Mac (needs Spotlight), from the repository root:

```sh
grep -oE 'id[0-9]+' app-store.md | tr -d id | while read -r id; do
  [ -n "$(mdfind "kMDItemAppStoreAdamID == $id")" ] || grep "id$id)" app-store.md
done
```
