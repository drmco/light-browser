# Android release test checklist

Do not publish a production build until these checks pass on real devices.

## Install and launch
- [ ] Install the APK on a current Android phone.
- [ ] Install the APK on an Android tablet.
- [ ] Confirm the LIGHT app icon and app name are correct.
- [ ] Launch, close and relaunch without a crash.
- [ ] Rotate the device and test portrait and landscape layouts.

## Browsing
- [ ] Open a normal HTTPS website.
- [ ] Open an HTTP website and confirm the browser displays it without silently changing the address.
- [ ] Enter plain search text and confirm LIGHT does not send it to an undisclosed search provider.
- [ ] Test malformed URLs and unsupported schemes.
- [ ] Test back, forward, refresh and home controls.
- [ ] Confirm invalid HTTPS certificates are rejected.
- [ ] Test sites that require sign-in and verify expected cookie behaviour.

## Bookmarks, history and privacy
- [ ] Save a bookmark, restart LIGHT and open it.
- [ ] Visit several HTTPS pages and verify history is recorded locally.
- [ ] Delete one history item and clear all history.
- [ ] Clear browsing data and verify cookies/cache/history are cleared.
- [ ] Verify bookmarks and notes remain after clearing browsing data.
- [ ] Confirm no browsing history is transmitted by the app.

## Downloads
- [ ] Download a small file from a public HTTPS website.
- [ ] Confirm Android's download notification appears.
- [ ] Confirm the file appears in the device's public Downloads folder.
- [ ] Open a completed download from LIGHT.
- [ ] Remove a download record and verify the Android download is removed.
- [ ] Test a failed URL, duplicate filename, large file and a download that requires login.
- [ ] Confirm unsupported blob-based downloads fail gracefully.

## Customization
- [ ] Change accent colour and HEX value, then restart.
- [ ] Change font and home widgets, then restart.
- [ ] Set each stock wallpaper.
- [ ] Choose a still wallpaper and a muted looping video wallpaper.
- [ ] Verify the app remains responsive on a lower-memory device.

## Script feature
- [ ] Install only a script you trust.
- [ ] Verify it runs only on the exact approved HTTPS domain and its subdomains.
- [ ] Disable it and verify it no longer injects.
- [ ] Remove it and verify it is no longer stored.
- [ ] Do not describe this feature as Chrome or Firefox extension compatibility.

## Release checks
- [ ] Set up a protected, persistent Android release signing key.
- [ ] Build and verify a signed APK and, if publishing through Google Play, a signed Android App Bundle.
- [ ] Add a real support contact and review privacy/terms disclosures.
- [ ] Complete store listing, content rating, data safety and target API declarations.
- [ ] Test the signed release build, not only a CI debug-signed artifact.
