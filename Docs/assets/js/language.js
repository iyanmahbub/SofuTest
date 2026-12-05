"use strict";
(() => {
	const dictionary = {
		"Native App": "মূল অ্যাপ",
		"Walkthrough mode": "প্রিভিউ মোড",
		"Import & Inspect": "আনুন ও পরীক্ষা করুন",
		"Select Identity": "পরিচয় বেছে নিন",
		"Customize App": "অ্যাপ সাজান",
		"Trust & Launch": "ট্রাস্ট করে খুলুন",
		"Open a-Shell": "a-Shell খুলুন",
		"Paste & Run": "পেস্ট করে চালান",
		"Download & Verify": "ডাউনলোড ও পরীক্ষা",
		"Saved & Ready": "সেভ হয়েছে, প্রস্তুত",
		"Select an IPA or browse the catalog.":
			"IPA বেছে নিন বা ক্যাটালগ দেখুন।",
		"Package metadata · ready to inspect":
			"প্যাকেজের তথ্য · পরীক্ষার জন্য প্রস্তুত",
		Source: "উৎস",
		"Files or catalog": "Files বা ক্যাটালগ",
		"Attach your certificate and provisioning profile.":
			"সার্টিফিকেট ও প্রভিশনিং প্রোফাইল যোগ করুন।",
		"APP DETAILS": "অ্যাপের বিবরণ",
		"Edit the name, icon or bundle identifier.":
			"নাম, আইকন বা বান্ডল ID বদলান।",
		"My Custom App": "আমার কাস্টম অ্যাপ",
		"App icon": "অ্যাপ আইকন",
		"Custom artwork": "নিজের ছবি",
		"Review changes": "পরিবর্তন দেখুন",
		"Preview settings do not change an installed app.":
			"প্রিভিউর সেটিংসে ইনস্টল করা অ্যাপ বদলায় না।",
		"ON YOUR DEVICE": "আপনার ডিভাইসে",
		"Sign locally in SofuTest, then install on device.":
			"SofuTest-এ লোকাল সাইন করে ডিভাইসে ইনস্টল করুন।",
		"Your signing identity": "আপনার সাইনিং পরিচয়",
		"Next step": "পরের ধাপ",
		"Review & sign": "দেখে সাইন করুন",
		"Your next launch.": "এবার অ্যাপ খুলুন।",
		"Follow the iOS trust prompts, then open your app.":
			"iOS-এর ট্রাস্ট নির্দেশনা মেনে অ্যাপ খুলুন।",
		"Settings → General → VPN & Device Management":
			"Settings → General → VPN & Device Management",
		"Trust profile": "প্রোফাইল ট্রাস্ট",
		"When required": "প্রয়োজন হলে",
		"Open app": "অ্যাপ খুলুন",
		"Trust steps depend on your installation method.":
			"ইনস্টল পদ্ধতি অনুযায়ী ট্রাস্টের ধাপ বদলায়।",
		"Start on iPhone.": "iPhone থেকেই শুরু।",
		"ZERO-PC SETUP": "কম্পিউটার ছাড়া সেটআপ",
		"Open a-Shell or a-Shell mini on your iPhone.":
			"iPhone-এ a-Shell বা a-Shell mini খুলুন।",
		"Recommended terminal": "প্রস্তাবিত টার্মিনাল",
		Device: "ডিভাইস",
		"Your iPhone": "আপনার iPhone",
		"Open terminal": "টার্মিনাল খুলুন",
		"Use the recommended command beside this preview.":
			"প্রিভিউর পাশের প্রস্তাবিত কমান্ড ব্যবহার করুন।",
		"One line. Ready.": "এক লাইনেই প্রস্তুত।",
		"THE COMMAND": "কমান্ড",
		"Paste the portable command, then press Return.":
			"কমান্ড পেস্ট করে Return চাপুন।",
		"Download Stable": "স্টেবল ডাউনলোড",
		"No computer required": "কম্পিউটার লাগবে না",
		Channel: "চ্যানেল",
		"The terminal command always downloads Stable.":
			"টার্মিনাল কমান্ড সবসময় স্টেবল ডাউনলোড করে।",
		"Check the package.": "প্যাকেজ পরীক্ষা করুন।",
		"DOWNLOAD CHECK": "ডাউনলোড পরীক্ষা",
		"Download the IPA and check its ZIP header.":
			"IPA ডাউনলোড করে ZIP হেডার পরীক্ষা করুন।",
		"ZIP header: PK 03 04": "ZIP হেডার: PK 03 04",
		"Existing files": "আগের ফাইল",
		"Never overwritten": "ওভাররাইট হয় না",
		"A ZIP header check is not signature verification.":
			"ZIP হেডার পরীক্ষা সিগনেচার যাচাই নয়।",
		"Ready in Files.": "Files-এ প্রস্তুত।",
		"YOUR DOCUMENTS": "আপনার Documents",
		"Find the IPA in Documents and open your signer.":
			"Documents-এ IPA খুঁজে সাইনার খুলুন।",
		"Files → a-Shell → Documents": "Files → a-Shell → Documents",
		"Downloading does not sign, install or trust the app.":
			"ডাউনলোডে অ্যাপ সাইন, ইনস্টল বা ট্রাস্ট হয় না।",

		"Use step buttons": "ধাপের বোতাম ব্যবহার করুন",
		"Copy failed": "কপি হয়নি",
		Copied: "কপি হয়েছে",
		"SOFUTEST BY IYAN MAHBUB": "IYAN MAHBUB-এর SOFUTEST",
		"Release channel": "রিলিজ চ্যানেল",
		Stable: "স্টেবল",
		Nightly: "নাইটলি",
		Dev: "ডেভ",
		"Release details unavailable": "রিলিজের তথ্য পাওয়া যায়নি",
		"Size unavailable": "আকারের তথ্য নেই",
		"Browse Releases if live package details are unavailable.":
			"লাইভ তথ্য না পেলে রিলিজ পাতা দেখুন।",
		"Downloading is not signing or installation.":
			"ডাউনলোড মানেই সাইন বা ইনস্টল নয়।",
		"RECOMMENDED TERMINAL": "প্রস্তাবিত টার্মিনাল",
		"Save the latest stable IPA to Documents.":
			"সর্বশেষ স্টেবল IPA Documents-এ রাখুন।",
		"The terminal command downloads Stable, regardless of the selected channel.":
			"বেছে নেওয়া চ্যানেল যেটিই হোক, এই কমান্ড স্টেবল IPA ডাউনলোড করে।",
		"More install options": "ইনস্টলের আরও উপায়",
		"A CLOSER LOOK": "কাছ থেকে দেখুন",
		"From IPA to your Home Screen.": "IPA থেকে আপনার হোম স্ক্রিনে।",
		"Signing walkthrough": "সাইনিংয়ের ধাপগুলো",
		"1. Import IPA": "১. IPA আনুন",
		"2. Select Cert": "২. সার্টিফিকেট বাছুন",
		"3. Sign & Install": "৩. সাইন ও ইনস্টল",
		"Pause walkthrough": "প্রিভিউ থামান",
		"Play walkthrough": "প্রিভিউ চালান",
		"ILLUSTRATIVE PREVIEW · NO FILES PROCESSED":
			"উদাহরণ প্রিভিউ · কোনো ফাইল প্রক্রিয়া হয় না",
		"Choose your channel and save the package.":
			"চ্যানেল বেছে প্যাকেজটি সেভ করুন।",
		"Open Signer": "সাইনার খুলুন",
		"Import it into SofuTest or your signing app.":
			"SofuTest বা আপনার সাইনিং অ্যাপে আনুন।",
		"Install & Trust": "ইনস্টল ও ট্রাস্ট",
		"Sign with a valid identity, then follow the iOS prompts.":
			"বৈধ পরিচয়ে সাইন করে iOS-এর নির্দেশনা অনুসরণ করুন।",
		"Mobile QR & Share Link": "মোবাইল QR ও লিংক শেয়ার",
		"QR code for the SofuTest portal": "SofuTest পোর্টালের QR কোড",
		"Scan with your iPhone camera to open this channel on the portal.":
			"এই চ্যানেল খুলতে iPhone-এর ক্যামেরা দিয়ে স্ক্যান করুন।",
		"Copy link": "লিংক কপি",
		"Share link": "লিংক শেয়ার",
		"AltStore / SideStore source": "AltStore / SideStore সোর্স",
		"Add this public SofuTest source URL in a compatible client.":
			"সামঞ্জস্যপূর্ণ ক্লায়েন্টে SofuTest-এর এই প্রকাশ্য সোর্স URL যোগ করুন।",
		"Copy source URL": "সোর্স URL কপি",
		"All source clients ›": "সব সোর্স ক্লায়েন্ট ›",
		"SHA-256 & release notes": "SHA-256 ও রিলিজ নোট",
		"Compare the publisher-provided digest with your downloaded file. A checksum does not establish certificate trust.":
			"ডাউনলোড করা ফাইলের সঙ্গে প্রকাশকের দেওয়া ডাইজেস্ট মেলান। চেকসাম সার্টিফিকেটের বিশ্বস্ততা নিশ্চিত করে না।",
		"Checksum not published for this asset.":
			"এই ফাইলের চেকসাম প্রকাশ করা হয়নি।",
		"Copy checksum": "চেকসাম কপি",
		"Visit Releases for published notes.":
			"প্রকাশিত নোটের জন্য রিলিজ পাতা দেখুন।",
		"Full release notes ›": "সম্পূর্ণ রিলিজ নোট ›",
		"Alternative terminals & iSH (Legacy x86)":
			"অন্যান্য টার্মিনাল ও iSH (পুরোনো x86)",
		"No published package": "প্রকাশিত প্যাকেজ নেই",
		"Published package. Signing is a separate step.":
			"প্রকাশিত প্যাকেজ। সাইন করতে হবে আলাদাভাবে।",
		"Live feed unavailable. Browse Releases or try again later.":
			"লাইভ ফিড পাওয়া যাচ্ছে না। রিলিজ পাতা দেখুন বা পরে চেষ্টা করুন।",
		"No SofuTest package published in this feed yet.":
			"এই ফিডে এখনো SofuTest প্যাকেজ প্রকাশ হয়নি।",
		"No package published for this channel yet.":
			"এই চ্যানেলের প্যাকেজ এখনো প্রকাশ হয়নি।",
		"Browse Releases ↗": "রিলিজ দেখুন ↗",
		"Link shared.": "লিংক শেয়ার হয়েছে।",
		"Link copied.": "লিংক কপি হয়েছে।",
		"Copy the link above to share.": "শেয়ার করতে ওপরের লিংক কপি করুন।",
		"Sharing cancelled.": "শেয়ার বাতিল করা হয়েছে।",
		"Sharing unavailable. Copy the link instead.":
			"শেয়ার করা যাচ্ছে না। লিংক কপি করুন।",
		"QR unavailable. Copy the link instead.":
			"QR পাওয়া যাচ্ছে না। লিংক কপি করুন।",
		"YOUR FILES": "আপনার ফাইল",
		"Import an IPA.": "একটি IPA আনুন।",
		"Start with an app you trust.": "বিশ্বাসযোগ্য অ্যাপ দিয়ে শুরু করুন।",
		"Example package · ready to import":
			"নমুনা প্যাকেজ · আনার জন্য প্রস্তুত",
		Files: "ফাইল",
		Import: "আনুন",
		"Illustrative preview. No file is opened.":
			"উদাহরণ প্রিভিউ। কোনো ফাইল খোলা হয় না।",
		"YOUR IDENTITY": "আপনার পরিচয়",
		"Select a certificate.": "সার্টিফিকেট বেছে নিন।",
		"Bring your own signing identity.": "নিজের সাইনিং পরিচয় ব্যবহার করুন।",
		"Personal identity": "ব্যক্তিগত পরিচয়",
		Profile: "প্রোফাইল",
		Selected: "বাছাই করা",
		"Use this identity": "এই পরিচয় ব্যবহার করুন",
		"Example only. This is not a live certificate check.":
			"শুধুই উদাহরণ। এটি লাইভ সার্টিফিকেট পরীক্ষা নয়।",
		"YOUR HOME SCREEN": "আপনার হোম স্ক্রিন",
		"Sign. Then install.": "সাইন করুন। তারপর ইনস্টল।",
		"Complete the steps in the native app.":
			"মূল অ্যাপে ধাপগুলো সম্পন্ন করুন।",
		"Ready for your next step": "পরের ধাপের জন্য প্রস্তুত",
		"Preview complete": "প্রিভিউ সম্পূর্ণ",
		Review: "পর্যালোচনা",
		"No signing or installation happens in this preview.":
			"এই প্রিভিউতে সাইন বা ইনস্টল হয় না।",

		Apps: "অ্যাপস",
		Companions: "সহযোগী অ্যাপ",
		"Tools ▾": "টুলস ▾",
		"IPSW Firmware Explorer": "IPSW ফার্মওয়্যার এক্সপ্লোরার",
		"Web IPA Signer": "ওয়েব IPA সাইনার",
		"Profile & UDID Viewer": "প্রোফাইল ও UDID দেখুন",
		"DNS Builder": "DNS তৈরি করুন",
		"iTunes App Lookup": "iTunes অ্যাপ খুঁজুন",
		"Apple Shortcuts": "Apple শর্টকাটস",
		"Device desk & reminders": "ডিভাইস ডেস্ক ও রিমাইন্ডার",
		"Sources & clients": "সোর্স ও ক্লায়েন্ট",
		"BETTER TOGETHER": "একসঙ্গে আরও ভালো",
		"Companion Runtimes & Signers": "সহযোগী রানটাইম ও সাইনার",
		"Choose a channel. Keep your own signing identity.":
			"পছন্দের চ্যানেল বেছে নিন। নিজের সাইনিং পরিচয় ব্যবহার করুন।",
		"Checking upstream releases…": "মূল প্রকল্পের রিলিজ দেখা হচ্ছে…",
		"Open in SofuTest": "SofuTest-এ খুলুন",
		"Send to iPhone (QR)": "iPhone-এ পাঠান (QR)",
		"Download Stable IPA": "স্টেবল IPA ডাউনলোড",
		"Download Nightly IPA": "নাইটলি IPA ডাউনলোড",
		Retry: "আবার চেষ্টা করুন",
		"Companion signer": "সহযোগী সাইনার",
		"Visit the publisher for the current release and device requirements.":
			"বর্তমান রিলিজ ও ডিভাইসের প্রয়োজনীয়তা জানতে প্রকাশকের সাইট দেখুন।",
		"Get Zeus ↗": "Zeus নিন ↗",
		"Find Zeus in catalog ›": "ক্যাটালগে Zeus খুঁজুন ›",
		"Stable and Nightly must include the combined LiveContainer+SideStore.ipa asset. Nightly builds may be unstable. Downloading does not sign, install or renew an app.":
			"স্টেবল ও নাইটলি রিলিজে একসঙ্গে থাকা LiveContainer+SideStore.ipa ফাইল লাগবে। নাইটলি বিল্ডে সমস্যা থাকতে পারে। ডাউনলোড করলেই অ্যাপ সাইন, ইনস্টল বা নবায়ন হয় না।",
		"Combined IPA unavailable for this channel. Check upstream releases.":
			"এই চ্যানেলে একসঙ্গে থাকা IPA পাওয়া যায়নি। মূল প্রকল্পের রিলিজ দেখুন।",
		"Release service unavailable. Retry or visit upstream.":
			"রিলিজ সার্ভিসে সংযোগ হচ্ছে না। আবার চেষ্টা করুন বা মূল প্রকল্পের সাইট দেখুন।",
		"More from SofuTest": "SofuTest-এর আরও সুবিধা",
		"Product story": "পণ্য পরিচিতি",
		"Explore SofuTest": "SofuTest ঘুরে দেখুন",
		"Apps & utilities carousel": "অ্যাপ ও টুলসের তালিকা",
		"Interactive showcase": "ইন্টারঅ্যাকটিভ প্রিভিউ",
		"Look up public App Store metadata by numeric app ID.":
			"অ্যাপের সংখ্যাযুক্ত ID দিয়ে App Store-এর প্রকাশ্য তথ্য খুঁজুন।",
		"App Store ID": "App Store ID",
		"Store region": "স্টোরের অঞ্চল",
		"United States": "যুক্তরাষ্ট্র",
		Bangladesh: "বাংলাদেশ",
		"United Kingdom": "যুক্তরাজ্য",
		"Look up app": "অ্যাপ খুঁজুন",
		"Looking up app…": "অ্যাপ খোঁজা হচ্ছে…",
		"No app found in this region.": "এই অঞ্চলে অ্যাপ পাওয়া যায়নি।",
		"View in App Store ↗": "App Store-এ দেখুন ↗",
		"Public App Store metadata.": "App Store-এর প্রকাশ্য তথ্য।",
		"Lookup unavailable. Check your connection and try again.":
			"তথ্য পাওয়া যাচ্ছে না। সংযোগ দেখে আবার চেষ্টা করুন।",
		"Public metadata only. This tool does not download an App Store IPA. Requires access to Apple’s lookup API.":
			"শুধু প্রকাশ্য তথ্য। এই টুল App Store-এর IPA ডাউনলোড করে না। Apple-এর লুকআপ API-তে সংযোগ প্রয়োজন।",

		"SOFUTEST. ON YOUR TERMS.": "SOFUTEST। আপনার মতো করে।",
		"A place for every app.": "প্রতিটি অ্যাপের নিজের জায়গা।",
		"From your first install to your next favorite.":
			"প্রথম ইনস্টল থেকে পরের প্রিয় অ্যাপ পর্যন্ত।",
		"Explore the Store": "স্টোর দেখুন",
		"Explore the tools": "টুলগুলো দেখুন",
		"Discover SofuTest": "SofuTest সম্পর্কে জানুন",
		"YOUR SIGNATURE": "আপনার স্বাক্ষর",
		"Made personal.": "আপনার নিজের।",
		"Signed on device.": "ডিভাইসেই সাইন করুন।",
		"Apple ID & .p12 signing in the native app.":
			"মূল অ্যাপে Apple ID ও .p12 দিয়ে সাইন করুন।",
		"Learn more ›": "বিস্তারিত জানুন ›",
		"Open ›": "খুলুন ›",
		"Browser tools inspect metadata. Signing happens in the app.":
			"ব্রাউজার টুলে মেটাডেটা দেখা যায়। সাইন হয় মূল অ্যাপে।",
		"A whole world": "অ্যাপের এক",
		"of apps.": "বিশাল জগৎ।",
		"Original icons. One live catalog.": "আসল আইকন। এক লাইভ ক্যাটালগ।",
		"Source-reported metadata. Review publishers before installing.":
			"তথ্য উৎস থেকে নেওয়া। ইনস্টল করার আগে প্রকাশক যাচাই করুন।",
		"More room.": "আরও জায়গা।",
		"Less routine.": "কম ঝামেলা।",
		"Your companion apps and renewal reminders.":
			"সহযোগী অ্যাপ ও নবায়নের রিমাইন্ডার।",
		"0 MB reminders. No automatic renewal engine is bundled.":
			"০ MB রিমাইন্ডার। স্বয়ংক্রিয় নবায়ন ব্যবস্থা যুক্ত নেই।",
		"FIRMWARE & UTILITIES": "ফার্মওয়্যার ও টুলস",
		"Your device.": "আপনার ডিভাইস।",
		"In better detail.": "আরও বিস্তারিতভাবে।",
		"Find firmware. Inspect profiles. Build your setup.":
			"ফার্মওয়্যার খুঁজুন। প্রোফাইল দেখুন। নিজের সেটআপ তৈরি করুন।",
		"Live signing status from ipsw.me, when available.":
			"পাওয়া গেলে ipsw.me থেকে লাইভ সাইনিং তথ্য।",
		"Previous apps": "আগের অ্যাপগুলো",
		"Next apps": "পরের অ্যাপগুলো",
		"Apps and browser utilities": "অ্যাপ ও ব্রাউজার টুলস",
		"Install & Setup": "ইনস্টল ও সেটআপ",
		"Catalog & Sources": "ক্যাটালগ ও সোর্স",
		"Browser Tools": "ব্রাউজার টুলস",
		"Compatibility & Help": "সামঞ্জস্য ও সহায়তা",
		"SofuTest & Developer": "SofuTest ও ডেভেলপার",
		"Source hub": "সোর্স হাব",
		"IPA Inspector": "IPA ইন্সপেক্টর",
		"SofuTest by Iyan Mahbub. Independent tools for your iPhone and iPad.":
			"Iyan Mahbub-এর SofuTest। আপনার iPhone ও iPad-এর জন্য স্বতন্ত্র টুলস।",
		"Installation requires a compatible device and valid signing identity. Catalog entries are provided by their publishers, not independently verified. Interface previews are illustrative, not device screenshots.":
			"ইনস্টল করতে সামঞ্জস্যপূর্ণ ডিভাইস ও বৈধ সাইনিং পরিচয় লাগে। ক্যাটালগের তথ্য প্রকাশকের দেওয়া, স্বাধীনভাবে যাচাই করা নয়। ইন্টারফেস প্রিভিউ উদাহরণ, ডিভাইসের স্ক্রিনশট নয়।",
		"Firmware availability and certificate reports can change. Profile inspection does not verify trust. Browser IPA signing and automatic renewal are not implemented.":
			"ফার্মওয়্যার ও সার্টিফিকেটের তথ্য বদলাতে পারে। প্রোফাইল দেখলেই বিশ্বস্ততা যাচাই হয় না। ব্রাউজারে IPA সাইনিং ও স্বয়ংক্রিয় নবায়ন যুক্ত নেই।",
		"Copyright © 2026 Iyan Mahbub. All rights reserved.":
			"কপিরাইট © ২০২৬ Iyan Mahbub। সর্বস্বত্ব সংরক্ষিত।",
		"Portal Preferences": "পোর্টালের পছন্দসমূহ",
		"Close preferences": "পছন্দসমূহ বন্ধ করুন",
		"Settings & 12-Tab Customizer": "সেটিংস ও ১২-ট্যাব কাস্টমাইজার",
		"Customize this preview. Native device settings stay in the app.":
			"এই প্রিভিউ নিজের মতো করুন। ডিভাইসের সেটিংস মূল অ্যাপেই থাকে।",
		"Preview customizer": "প্রিভিউ কাস্টমাইজার",
		Appearance: "চেহারা",
		Accent: "অ্যাকসেন্ট",
		Density: "বিন্যাস",
		Language: "ভাষা",
		Privacy: "গোপনীয়তা",
		"Show preview": "প্রিভিউ দেখুন",
		Comfortable: "প্রশস্ত",
		Compact: "সংক্ষিপ্ত",
		Sage: "সেজ",
		Sky: "আকাশি",
		Sand: "বালুরঙা",
		Blue: "নীল",
		"Files are inspected locally. Theme, language and layout preferences are stored in this browser. Live catalogs and firmware require network access.":
			"ফাইল এই ডিভাইসেই পরীক্ষা করা হয়। থিম, ভাষা ও বিন্যাস এই ব্রাউজারে রাখা হয়। লাইভ ক্যাটালগ ও ফার্মওয়্যারের জন্য ইন্টারনেট লাগে।",

		"Quick search": "দ্রুত খুঁজুন",
		"Close search": "সার্চ বন্ধ করুন",
		"Search tools or apps": "টুল বা অ্যাপ খুঁজুন",
		"Search the catalog ↗": "ক্যাটালগে খুঁজুন ↗",
		"SOFUTEST TOOLS": "SOFUTEST টুলস",
		"YOUR DEVICE DESK": "আপনার ডিভাইস ডেস্ক",
		"One place.": "এক জায়গায়।",
		"All the useful tools.": "দরকারি সব টুল।",
		"Choose the setup that matches your device.":
			"আপনার ডিভাইসের উপযোগী সেটআপ বেছে নিন।",
		"Checking connection…": "সংযোগ দেখা হচ্ছে…",
		"Certificate report pending": "সার্টিফিকেট রিপোর্টের অপেক্ষায়",
		"Next scheduled check: —": "পরের নির্ধারিত পরীক্ষা: —",
		"Firmware Explorer": "ফার্মওয়্যার এক্সপ্লোরার",
		"Find signed releases for your device.":
			"আপনার ডিভাইসের সাইন করা রিলিজ খুঁজুন।",
		"Profile Inspector": "প্রোফাইল ইন্সপেক্টর",
		"Entitlements, device IDs and expiry.":
			"এনটাইটেলমেন্ট, ডিভাইস আইডি ও মেয়াদ।",
		"DNS Profile Builder": "DNS প্রোফাইল বিল্ডার",
		"Your resolver. Your domain list.":
			"আপনার রিজলভার। আপনার ডোমেইনের তালিকা।",
		"Source Builder": "সোর্স বিল্ডার",
		"Publish a collection in JSON.": "JSON-এ অ্যাপের সংগ্রহ তৈরি করুন।",
		"Firmware signing": "ফার্মওয়্যার সাইনিং",
		"Choose a device in the explorer to check signing status.":
			"সাইনিংয়ের অবস্থা জানতে এক্সপ্লোরারে ডিভাইস বেছে নিন।",
		"Open explorer ↗": "এক্সপ্লোরার খুলুন ↗",
		"Renewal reminder": "নবায়নের রিমাইন্ডার",
		"A calendar reminder, seven days from your chosen signing date.":
			"আপনার দেওয়া সাইনিং তারিখের সাত দিন পর ক্যালেন্ডারে মনে করাবে।",
		"Signing date": "সাইনিংয়ের তারিখ",
		"Add to Calendar ↓": "ক্যালেন্ডারে যোগ করুন ↓",
		"A reminder—not automatic renewal. Actual profile expiry may differ.":
			"এটি রিমাইন্ডার—স্বয়ংক্রিয় নবায়ন নয়। প্রোফাইলের প্রকৃত মেয়াদ আলাদা হতে পারে।",
		"ONE SOURCE. YOUR CLIENT.": "এক সোর্স। আপনার পছন্দের ক্লায়েন্ট।",
		"Bring the collection.": "সংগ্রহটি সঙ্গে নিন।",
		"OmniSource · use a compatible client to add the feed.":
			"OmniSource · ফিড যোগ করতে উপযুক্ত ক্লায়েন্ট ব্যবহার করুন।",
		"Copy source URL ↗": "সোর্সের লিংক কপি করুন ↗",
		"Source URL copied.": "সোর্সের লিংক কপি হয়েছে।",
		"Client URL handlers vary by version. If a handoff fails, paste the source URL in the client. LiveContainer has no universal source-import URL; use its companion installer.":
			"ক্লায়েন্টের সংস্করণভেদে লিংক হ্যান্ডলার আলাদা। কাজ না হলে ক্লায়েন্টে সোর্সের লিংক পেস্ট করুন। LiveContainer-এর সর্বজনীন সোর্স ইমপোর্ট লিংক নেই; এর সহযোগী ইনস্টলার ব্যবহার করুন।",
		"LiveContainer · copy for companion":
			"LiveContainer · সহযোগী অ্যাপের জন্য কপি",
		"LATEST RELEASE": "সর্বশেষ রিলিজ",
		"What changed.": "কী বদলেছে।",
		"Release notes ↗": "রিলিজের বিবরণ ↗",
		"Loading release notes…": "রিলিজের বিবরণ লোড হচ্ছে…",
		"Release API unavailable. Open the release notes link.":
			"রিলিজ API পাওয়া যাচ্ছে না। রিলিজের বিবরণের লিংক খুলুন।",
		"No release notes published.": "রিলিজের বিবরণ প্রকাশিত হয়নি।",
		"A USEFUL NEXT STEP": "পরের দরকারি ধাপ",
		"Let’s narrow it down.": "সমস্যাটা খুঁজে দেখি।",
		"What stopped working?": "কোথায় সমস্যা হচ্ছে?",
		"Choose an issue": "সমস্যা বেছে নিন",
		"Install does nothing": "ইনস্টলে কিছু হচ্ছে না",
		"App will not open": "অ্যাপ খুলছে না",
		"Signing failed": "সাইনিং ব্যর্থ",
		"Source or app download failed": "সোর্স বা অ্যাপ ডাউনলোড ব্যর্থ",
		"JIT is unavailable": "JIT পাওয়া যাচ্ছে না",
		"On iPhone or iPad: choose Direct Install or a terminal route.":
			"iPhone বা iPad-এ: সরাসরি ইনস্টল বা টার্মিনাল বেছে নিন।",
		"On iPhone or iPad: open this page in Safari for install links.":
			"iPhone বা iPad-এ: ইনস্টল লিংকের জন্য পাতাটি Safari-তে খুলুন।",
		"On a computer: download an IPA, or scan an app’s QR code on your iPhone.":
			"কম্পিউটারে: IPA ডাউনলোড করুন, অথবা iPhone দিয়ে অ্যাপের QR কোড স্ক্যান করুন।",
		"Browser online": "ব্রাউজার অনলাইনে আছে",
		"Offline · saved tools available":
			"অফলাইন · সেভ করা টুল ব্যবহার করতে পারবেন",
		Settings: "সেটিংস",
		Theme: "থিম",
		"Choose a preview accent": "প্রিভিউয়ের রং বেছে নিন",
		"Preview only. Device settings stay in the native app.":
			"এটি শুধু প্রিভিউ। ডিভাইসের সেটিংস নেটিভ অ্যাপেই থাকে।",
		"Preview settings": "সেটিংসের প্রিভিউ",
		"Search preview": "প্রিভিউতে খুঁজুন",
		"Sage accent": "সেজ রং",
		"Sky accent": "আকাশি রং",
		"Sand accent": "বালির রং",
		"Icon unavailable": "আইকন পাওয়া যাচ্ছে না",
		"Read entitlements, signing expiry and included device IDs. Files stay in this browser.":
			"এনটাইটেলমেন্ট, সাইনিংয়ের মেয়াদ ও অন্তর্ভুক্ত ডিভাইস আইডি দেখুন। ফাইল এই ব্রাউজারেই থাকে।",
		"Provisioning profile · up to 5 MB":
			"প্রভিশনিং প্রোফাইল · সর্বোচ্চ ৫ MB",
		"Metadata only. CMS signatures and device eligibility are not verified.":
			"শুধু মেটাডেটা। CMS সিগনেচার ও ডিভাইসের যোগ্যতা যাচাই করা হয় না।",
		"Choose a resolver and the domains it should handle.":
			"রিজলভার এবং এর আওতায় থাকা ডোমেইন বেছে নিন।",
		"HTTPS DNS resolver": "HTTPS DNS রিজলভার",
		"Domains · one per line": "ডোমেইন · প্রতি লাইনে একটি",
		"Download profile ↓": "প্রোফাইল ডাউনলোড করুন ↓",
		"Only listed domains use this resolver. This creates an unsigned, removable DNS profile—not an MDM enrollment or certificate repair.":
			"শুধু তালিকার ডোমেইন এই রিজলভার ব্যবহার করবে। এটি সিগনেচারবিহীন, সরানো যায় এমন DNS প্রোফাইল—MDM এনরোলমেন্ট বা সার্টিফিকেট মেরামত নয়।",
		"Profile ready. Review it in Settings before installation.":
			"প্রোফাইল প্রস্তুত। ইনস্টলের আগে Settings-এ দেখে নিন।",
		"Create a compatible app source. No account or upload needed.":
			"উপযুক্ত অ্যাপ সোর্স তৈরি করুন। অ্যাকাউন্ট বা আপলোড লাগে না।",
		"Source name": "সোর্সের নাম",
		"App name": "অ্যাপের নাম",
		"Bundle identifier": "বান্ডেল আইডি",
		"Original app icon URL": "অ্যাপের আসল আইকনের লিংক",
		"Download source JSON ↓": "সোর্স JSON ডাউনলোড করুন ↓",
		"My collection": "আমার সংগ্রহ",
		"My app": "আমার অ্যাপ",
		"Find a device. Check the latest reported signing status. Download from the original firmware host.":
			"ডিভাইস খুঁজুন। সর্বশেষ রিপোর্ট অনুযায়ী সাইনিংয়ের অবস্থা দেখুন। মূল ফার্মওয়্যার হোস্ট থেকে ডাউনলোড করুন।",
		"Find an iPhone or iPad": "iPhone বা iPad খুঁজুন",
		"Search name or identifier": "নাম বা আইডি দিয়ে খুঁজুন",
		Device: "ডিভাইস",
		"Loading devices…": "ডিভাইস লোড হচ্ছে…",
		"Signed only": "শুধু সাইন করা",
		"Refresh status ↻": "অবস্থা আবার দেখুন ↻",
		"Connecting to firmware API…": "ফার্মওয়্যার API-এ যুক্ত হচ্ছে…",
		"Status is reported by the IPSW API at fetch time and may change. A signed release is not a guarantee that your device can restore or downgrade.":
			"IPSW API থেকে তথ্য আনার সময়ের অবস্থা দেখানো হয়; পরে বদলাতে পারে। সাইন করা রিলিজ হলেও আপনার ডিভাইসে রিস্টোর বা ডাউনগ্রেড হবেই—এমন নিশ্চয়তা নেই।",
		"Choose a device": "ডিভাইস বেছে নিন",
		"Choose a device.": "ডিভাইস বেছে নিন।",
		"Checking live firmware status…":
			"লাইভ ফার্মওয়্যারের অবস্থা দেখা হচ্ছে…",
		"Reported signed": "রিপোর্ট অনুযায়ী সাইন করা",
		"Reported unsigned": "রিপোর্ট অনুযায়ী সাইন করা নয়",
		"Status unknown": "অবস্থা অজানা",
		"Download IPSW ↗": "IPSW ডাউনলোড ↗",
		"Firmware API unavailable. Reconnect and refresh; no signing status is inferred.":
			"ফার্মওয়্যার API পাওয়া যাচ্ছে না। সংযোগ দিয়ে আবার দেখুন; সাইনিংয়ের অবস্থা অনুমান করা হয় না।",
		"Firmware API unavailable. Open explorer to retry.":
			"ফার্মওয়্যার API পাওয়া যাচ্ছে না। আবার চেষ্টা করতে এক্সপ্লোরার খুলুন।",
		"Inspect an IPA": "IPA পরীক্ষা করুন",
		"Read the app’s name, bundle ID, minimum iOS and privacy keys locally.":
			"অ্যাপের নাম, বান্ডেল আইডি, সর্বনিম্ন iOS ও প্রাইভেসির তথ্য ডিভাইসেই দেখুন।",
		"IPA file · up to 64 MB": "IPA ফাইল · সর্বোচ্চ ৬৪ MB",
		"This browser tool inspects metadata; it does not sign an IPA or verify its code signature. Complete signing in SofuTest.":
			"এই ব্রাউজার টুল মেটাডেটা দেখায়; IPA সাইন বা কোড সিগনেচার যাচাই করে না। সাইনিং SofuTest-এ শেষ করুন।",
		"Reading IPA metadata…": "IPA-এর মেটাডেটা পড়া হচ্ছে…",
		"Open in Safari. If Direct Install is not ready, use the Computer tab to download the IPA.":
			"Safari-তে খুলুন। সরাসরি ইনস্টল প্রস্তুত না হলে কম্পিউটার ট্যাব থেকে IPA ডাউনলোড করুন।",
		"Review trust in Settings → General → VPN & Device Management. Expired or revoked signing needs a valid identity; DNS cannot repair it.":
			"Settings → General → VPN & Device Management-এ অনুমোদন দেখুন। মেয়াদোত্তীর্ণ বা বাতিল সাইনিংয়ে বৈধ পরিচয় লাগবে; DNS তা ঠিক করতে পারে না।",
		"Check certificate expiry, the provisioning profile, bundle identifier and signing tool’s error. Do not share private keys in support requests.":
			"সার্টিফিকেটের মেয়াদ, প্রোফাইল, বান্ডেল আইডি ও সাইনিং টুলের ত্রুটি দেখুন। সাহায্য চাইতে প্রাইভেট কী দেবেন না।",
		"Refresh the catalog, check the publisher’s URL and try Download IPA. A network failure does not establish app availability.":
			"ক্যাটালগ রিফ্রেশ করুন, প্রকাশকের লিংক দেখুন এবং IPA ডাউনলোড চেষ্টা করুন। নেটওয়ার্ক ব্যর্থ হলেই অ্যাপ নেই ধরে নেওয়া যায় না।",
		"This build has no native debugger adapter. A VPN or shortcut alone cannot enable JIT.":
			"এই বিল্ডে নেটিভ ডিবাগার অ্যাডাপ্টার নেই। শুধু VPN বা শর্টকাট দিয়ে JIT চালু হবে না।",

		"FROM YOUR CATALOG": "আপনার ক্যাটালগ থেকে",
		"Close app details": "অ্যাপের বিস্তারিত বন্ধ করুন",
		Version: "ভার্সন",
		Category: "ক্যাটাগরি",
		Source: "সোর্স",
		Publisher: "প্রকাশক",
		"Minimum iOS": "সর্বনিম্ন iOS",
		"Download size": "ডাউনলোডের আকার",
		"Download host": "ডাউনলোডের হোস্ট",
		"Send to iPhone ↗": "iPhone-এ পাঠান ↗",
		"Pick it up on your iPhone.": "আপনার iPhone-এ খুলুন।",
		"Scan with Camera, open the link, then tap Open SofuTest.":
			"Camera দিয়ে স্ক্যান করে লিংক খুলুন, তারপর SofuTest খুলুন বোতামে চাপুন।",
		"QR code for this app’s SofuTest handoff":
			"এই অ্যাপ SofuTest-এ পাঠানোর QR কোড",
		"Handoff link": "অ্যাপে পাঠানোর লিংক",
		"Generated on your device. No QR service receives this link.":
			"আপনার ডিভাইসেই তৈরি হয়। কোনো QR সেবায় এই লিংক পাঠানো হয় না।",
		"About this app": "এই অ্যাপ সম্পর্কে",
		"What’s new": "নতুন কী আছে",
		"App details come from the source. Review the publisher before installing.":
			"অ্যাপের তথ্য সোর্স থেকে নেওয়া। ইনস্টলের আগে প্রকাশককে দেখে নিন।",
		"QR unavailable. Copy the handoff link instead.":
			"QR তৈরি হচ্ছে না। অ্যাপে পাঠানোর লিংকটি কপি করুন।",
		"Select and copy the handoff link.":
			"অ্যাপে পাঠানোর লিংকটি বেছে কপি করুন।",
		"Copy URL prefix ↗": "লিংকের শুরুর অংশ কপি করুন ↗",
		"APPLE SHORTCUTS": "অ্যাপল শর্টকাটস",
		OPEN: "খুলুন",
		"HOME COMMAND CENTER": "হোম কমান্ড সেন্টার",
		"Your apps. Your signature. — SofuTest":
			"আপনার অ্যাপ। আপনার সিগনেচার। — SofuTest",
		"Skip to content": "মূল অংশে যান",
		"Main navigation": "প্রধান মেনু",
		"by Iyan Mahbub": "Iyan Mahbub-এর তৈরি",
		Install: "ইনস্টল",
		Shortcuts: "শর্টকাট",
		Catalog: "ক্যাটালগ",
		"Web Signer": "ওয়েব সাইনার",
		Language: "ভাষা",
		"Change color theme": "রঙের থিম বদলান",
		"Change theme": "থিম বদলান",
		"Get SofuTest": "SofuTest নিন",
		"SofuTest for iOS": "iOS-এর জন্য SofuTest",
		"Sign, clone, and run native iOS apps": "iOS অ্যাপ সাইন, ক্লোন ও চালান",
		"directly on your iPhone and iPad.": "সরাসরি আপনার iPhone ও iPad-এ।",
		"Your apps. Your signature. Your iPhone.":
			"আপনার অ্যাপ। আপনার সিগনেচার। আপনার iPhone।",
		"Direct Install": "সরাসরি ইনস্টল",
		"Zero-PC Setup": "কম্পিউটার ছাড়াই শুরু",
		"A closer look": "আরও কাছে দেখুন",
		"Made for your": "আপনার প্রতিদিনের",
		"daily app rotation.": "অ্যাপ ব্যবহারের সঙ্গী।",
		"Interactive app preview": "অ্যাপের ইন্টার‌্যাক্টিভ প্রিভিউ",
		Home: "হোম",
		Store: "স্টোর",
		Library: "লাইব্রেরি",
		Certificates: "সার্টিফিকেট",
		"One workspace.": "একটি ওয়ার্কস্পেস।",
		"Every IPA.": "সব IPA একসাথে।",
		"INTERACTIVE PRODUCT PREVIEW · TAP A TAB":
			"ইন্টার‌্যাক্টিভ প্রিভিউ · ট্যাবে চাপুন",
		"01 / MADE FOR iOS": "০১ / iOS-এর জন্য তৈরি",
		"Less setup. More doing.": "সেটআপ কম। কাজ বেশি।",
		"SCROLL TO EXPLORE ↓": "আরও দেখতে নিচে যান ↓",
		"THE EVERYDAY ESSENTIALS": "প্রতিদিনের দরকারি সবকিছু",
		"Feels right.": "ব্যবহারে স্বচ্ছন্দ।",
		"Right at your fingertips.": "সবই হাতের নাগালে।",
		"A place to discover.": "নতুন অ্যাপ খুঁজুন।",
		"A library to make your own.": "নিজের মতো লাইব্রেরি সাজান।",
		"And the tools to keep it all together.":
			"সব গুছিয়ে রাখার টুলও এখানেই।",
		"Pause motion Ⅱ": "অ্যানিমেশন থামান Ⅱ",
		"Resume motion ↗": "অ্যানিমেশন চালু করুন ↗",
		"App preview gallery": "অ্যাপের প্রিভিউ গ্যালারি",
		"Expand Featured Store product preview":
			"স্টোরের প্রিভিউ বড় করে দেখুন",
		"Featured Store": "বাছাই করা অ্যাপ",
		"Find your next favorite.": "পরের পছন্দের অ্যাপটি খুঁজুন।",
		"Expand On-Device Signing product preview":
			"ডিভাইসে সাইনিংয়ের প্রিভিউ বড় করে দেখুন",
		"On-Device Signing": "ডিভাইসেই সাইনিং",
		"Make it yours. Sign it here.": "নিজের মতো করুন। এখানেই সাইন করুন।",
		"Expand My Apps & LiveContainer product preview":
			"আপনার অ্যাপ ও LiveContainer-এর প্রিভিউ বড় করে দেখুন",
		"My Apps & LiveContainer": "আমার অ্যাপ ও LiveContainer",
		"Everything in its place.": "সবকিছু নিজের জায়গায়।",
		"Expand Certificates & OCSP product preview":
			"সার্টিফিকেট ও OCSP-এর প্রিভিউ বড় করে দেখুন",
		"Certificates & OCSP": "সার্টিফিকেট ও OCSP",
		"Your identities, at a glance.": "সাইনিং পরিচয় এক নজরে।",
		"Designed UI previews, not device captures. Select a screen to explore.":
			"এগুলো ডিজাইন প্রিভিউ, ডিভাইসের স্ক্রিনশট নয়। বিস্তারিত দেখতে একটি স্ক্রিন বেছে নিন।",
		"LET’S GET YOU SET UP": "চলুন শুরু করা যাক",
		"Meet your next": "আপনার হোম স্ক্রিনের",
		"Home Screen essential.": "নতুন সঙ্গী।",
		"Choose your route.": "আপনার উপায় বেছে নিন।",
		"We’ll keep it short.": "ধাপগুলো সংক্ষিপ্তই থাক।",
		"Installation method": "ইনস্টল করার উপায়",
		"Zero-PC Terminal": "কম্পিউটার ছাড়া টার্মিনাল",
		Computer: "কম্পিউটার",
		"Anti-Revoke DNS": "অ্যান্টি-রিভোক DNS",
		"ON YOUR iPHONE · NO COMPUTER": "আপনার iPHONE-এ · কম্পিউটার ছাড়াই",
		"A tap away.": "এক ট্যাপেই শুরু।",
		"Open in Safari. Install SofuTest.":
			"Safari-তে খুলুন। SofuTest ইনস্টল করুন।",
		"Then trust the profile in Settings.":
			"তারপর Settings থেকে প্রোফাইলটি অনুমোদন করুন।",
		"Checking certificate…": "সার্টিফিকেট যাচাই হচ্ছে…",
		"↻ Refresh": "↻ আবার দেখুন",
		"Checking signed release availability…": "সাইন করা রিলিজের খোঁজ চলছে…",
		"Install SofuTest ↗": "SofuTest ইনস্টল করুন ↗",
		"Optional DNS ↓": "ঐচ্ছিক DNS ↓",
		"SofuTest app icon": "SofuTest অ্যাপ আইকন",
		"YOUR APPS, ON YOUR TERMS.": "আপনার অ্যাপ, আপনার পছন্দে।",
		"DOWNLOAD ON YOUR DEVICE": "নিজের ডিভাইসেই ডাউনলোড",
		"A little terminal magic.": "একটি কমান্ড। একটি IPA।",
		"Copy a command. Run it in your terminal. Open the downloaded IPA in your signing app.":
			"কমান্ড কপি করে টার্মিনালে চালান। ডাউনলোড করা IPA আপনার সাইনিং অ্যাপে খুলুন।",
		"Copy ↗": "কপি করুন ↗",
		"View script ↗": "স্ক্রিপ্ট দেখুন ↗",
		"Downloads the IPA; signing is completed in-app. iSH needs wget and ca-certificates.":
			"এটি IPA ডাউনলোড করে; সাইনিং হবে অ্যাপের ভেতরে। iSH-এ wget ও ca-certificates লাগবে।",
		"MAC / WINDOWS": "MAC / WINDOWS",
		"A familiar connection.": "চেনা সংযোগে শুরু।",
		Download: "ডাউনলোড",
		"Save the latest SofuTest IPA to your computer.":
			"সর্বশেষ SofuTest IPA কম্পিউটারে সেভ করুন।",
		Connect: "সংযুক্ত করুন",
		"Connect your iPhone by USB. Unlock it and trust the computer.":
			"USB দিয়ে iPhone যুক্ত করুন। আনলক করে কম্পিউটারটিকে অনুমোদন দিন।",
		"Sign & install": "সাইন ও ইনস্টল",
		"Use your desktop signing tool. Enable Wi-Fi sync for future connections.":
			"ডেস্কটপের সাইনিং টুল ব্যবহার করুন। পরেরবারের জন্য Wi-Fi sync চালু করুন।",
		"Latest IPA ↗": "সর্বশেষ IPA ↗",
		"Download IPA ↗": "IPA ডাউনলোড ↗",
		"OPTIONAL NETWORK PROFILE": "ঐচ্ছিক নেটওয়ার্ক প্রোফাইল",
		"A different DNS route.": "DNS-এর ভিন্ন পথ।",
		"Add the profile in Settings → General → VPN & Device Management.":
			"Settings → General → VPN & Device Management থেকে প্রোফাইল যোগ করুন।",
		"Install DNS Profile ↓": "DNS প্রোফাইল ইনস্টল করুন ↓",
		"Routes selected domains through a third-party resolver. It cannot restore a revoked certificate.":
			"বাছাই করা ডোমেইনের DNS তৃতীয় পক্ষের রিজলভারে পাঠায়। বাতিল সার্টিফিকেট ফিরিয়ে আনতে পারে না।",
		"View resolver & 13 routed domains": "রিজলভার ও ১৩টি ডোমেইন দেখুন",
		"SIRI & SHORTCUTS": "SIRI ও শর্টকাট",
		"A shorter way": "আপনার পরের অ্যাপে",
		"to your next app.": "পৌঁছানোর ছোট পথ।",
		"Your routine. Fewer taps.": "প্রতিদিনের কাজে, ট্যাপ আরও কম।",
		"Get Shortcut": "শর্টকাট নিন",
		"Reminder workflow": "মনে করিয়ে দেওয়ার ব্যবস্থা",
		"Background 7-Day Auto-Refresh": "সাত দিনের ব্যাকগ্রাউন্ড রিফ্রেশ",
		"Set a weekly signing reminder and open the app’s update check. Profile renewal still happens in your signing tool.":
			"সাইনিংয়ের সাপ্তাহিক রিমাইন্ডার দিন এবং অ্যাপে আপডেট দেখুন। প্রোফাইল নবায়ন করতে সাইনিং টুলই লাগবে।",
		"Set up a routine ↗": "রুটিন তৈরি করুন ↗",
		"Download handoff": "ডাউনলোড অ্যাপে পাঠান",
		"1-Tap Quick Sign IPA": "এক ট্যাপে IPA সাইনিং শুরু",
		"Send an IPA URL to SofuTest, then choose your identity and sign on your iPhone.":
			"IPA লিংক SofuTest-এ পাঠান। তারপর পরিচয় বেছে iPhone-এই সাইন করুন।",
		"Build your shortcut ↗": "নিজের শর্টকাট তৈরি করুন ↗",
		"Files & links": "ফাইল ও লিংক",
		"Share Sheet IPA Import": "শেয়ার শিট থেকে IPA ইমপোর্ট",
		"Collect an IPA link in Shortcuts, or share a local IPA from Files to the native app.":
			"Shortcuts-এ IPA লিংক নিন, অথবা Files থেকে IPA সরাসরি অ্যাপে শেয়ার করুন।",
		"See the steps ↗": "ধাপগুলো দেখুন ↗",
		"Native adapter required": "নেটিভ অ্যাডাপ্টার প্রয়োজন",
		"Launch with JIT": "JIT দিয়ে চালু করুন",
		"Prepare a bundle-ID request. This build has no linked debugger adapter, so it cannot enable JIT.":
			"বান্ডেল আইডির অনুরোধ তৈরি করুন। এই বিল্ডে ডিবাগার অ্যাডাপ্টার নেই, তাই JIT চালু হবে না।",
		"View requirements ↗": "কী লাগবে দেখুন ↗",
		"Close setup": "সেটআপ বন্ধ করুন",
		"Build once in Shortcuts. No profile or account needed for setup.":
			"Shortcuts-এ একবার তৈরি করুন। সেটআপে প্রোফাইল বা অ্যাকাউন্ট লাগে না।",
		"IPA download URL": "IPA ডাউনলোডের লিংক",
		"Target bundle identifier": "অ্যাপের বান্ডেল আইডি",
		"Prepare action URL ↗": "অ্যাকশন লিংক তৈরি করুন ↗",
		"Copy action URL ↗": "অ্যাকশন লিংক কপি করুন ↗",
		"Open Shortcuts ↗": "Shortcuts খুলুন ↗",
		"Browse Gallery ↗": "গ্যালারি দেখুন ↗",
		"After setup, say “Siri, SofuTest” or add the shortcut to your Home Screen.":
			"সেটআপ শেষে বলুন “Siri, SofuTest”, অথবা শর্টকাটটি হোম স্ক্রিনে রাখুন।",
		"THE APP COLLECTION · OMNISOURCE": "অ্যাপের সংগ্রহ · OMNISOURCE",
		"A new favorite": "নতুন পছন্দের অ্যাপ",
		"is waiting.": "অপেক্ষায় আছে।",
		"Browse the collection.": "সংগ্রহ ঘুরে দেখুন।",
		"Send an IPA straight to SofuTest.": "IPA সরাসরি SofuTest-এ পাঠান।",
		"Filter apps": "অ্যাপ ফিল্টার",
		"All apps": "সব অ্যাপ",
		Utilities: "ইউটিলিটি",
		utilities: "ইউটিলিটি",
		Games: "গেমস",
		games: "গেমস",
		"Find an app": "অ্যাপ খুঁজুন",
		"Search apps": "অ্যাপ খুঁজুন",
		"Loading the collection…": "সংগ্রহ লোড হচ্ছে…",
		"More to discover ↓": "আরও অ্যাপ দেখুন ↓",
		"FIND YOUR FIT": "আপনার ডিভাইসের জন্য",
		"Your iPhone.": "আপনার iPhone।",
		"Your way in.": "আপনার উপায়।",
		"Signing support depends on your": "সাইনিং নির্ভর করে আপনার",
		"build, certificate and device.": "বিল্ড, সার্টিফিকেট ও ডিভাইসের ওপর।",
		"Installation compatibility by iOS version and method":
			"iOS সংস্করণ ও পদ্ধতি অনুযায়ী ইনস্টল সমর্থন",
		System: "সিস্টেম",
		Method: "পদ্ধতি",
		Requirements: "প্রয়োজনীয়তা",
		"On-device signing": "ডিভাইসেই সাইনিং",
		"Import a signing identity. Automatic self-pairing is not included.":
			"সাইনিং পরিচয় ইমপোর্ট করুন। স্বয়ংক্রিয় সেলফ-পেয়ারিং নেই।",
		"Check pairing support": "পেয়ারিং সমর্থন দেখুন",
		"Remote pairing requires a compatible native transport and record.":
			"রিমোট পেয়ারিংয়ে উপযুক্ত নেটিভ ট্রান্সপোর্ট ও রেকর্ড লাগবে।",
		"Check build requirements": "বিল্ডের প্রয়োজনীয়তা দেখুন",
		"Use a compatible release and signing identity. Pairing varies by build.":
			"উপযুক্ত রিলিজ ও সাইনিং পরিচয় ব্যবহার করুন। পেয়ারিং বিল্ডভেদে আলাদা।",
		"Enterprise / TrollStore": "এন্টারপ্রাইজ / TrollStore",
		"Device-dependent": "ডিভাইসের ওপর নির্ভরশীল",
		"Enterprise needs a valid certificate. Persistent installs require an eligible OS.":
			"এন্টারপ্রাইজে বৈধ সার্টিফিকেট লাগবে। স্থায়ী ইনস্টলে সমর্থিত OS প্রয়োজন।",
		"GOOD TO KNOW": "জেনে রাখা ভালো",
		"Small questions.": "ছোট প্রশ্ন।",
		"Short answers.": "সংক্ষিপ্ত উত্তর।",
		"How do I start?": "কীভাবে শুরু করব?",
		"Open this page in Safari on your iPhone and choose an installation method. Already have SofuTest? Browse the App Store above.":
			"iPhone-এর Safari-তে এই পাতা খুলে ইনস্টলের উপায় বেছে নিন। SofuTest আছে? ওপরের ক্যাটালগ ঘুরে দেখুন।",
		"Does the terminal command install the app?":
			"টার্মিনাল কমান্ড কি অ্যাপ ইনস্টল করে?",
		"It downloads the latest IPA to Files. Open that file in your signing app to finish.":
			"এটি সর্বশেষ IPA ফাইলে ডাউনলোড করে। শেষ করতে সাইনিং অ্যাপে ফাইলটি খুলুন।",
		"Why is Direct Install unavailable?": "সরাসরি ইনস্টল বন্ধ কেন?",
		"It needs a signed release, matching package metadata and a current verified certificate report. The Computer tab offers the release download.":
			"এর জন্য সাইন করা রিলিজ, মিলে যাওয়া প্যাকেজ তথ্য ও সাম্প্রতিক যাচাইকৃত সার্টিফিকেট রিপোর্ট লাগবে। কম্পিউটার ট্যাব থেকে রিলিজ ডাউনলোড করা যায়।",
		"Do I need the DNS profile?": "DNS প্রোফাইল কি লাগবেই?",
		"No. It’s optional, affects only the listed domains, and can be removed in Settings. It does not renew certificates.":
			"না। এটি ঐচ্ছিক এবং শুধু তালিকার ডোমেইনে প্রযোজ্য। Settings থেকে সরানো যায়। এটি সার্টিফিকেট নবায়ন করে না।",
		"Can I sign in the browser?": "ব্রাউজারে সাইন করা যাবে?",
		"The web handoff sends an IPA link to SofuTest. Certificates and signing stay in the native app.":
			"ওয়েব পাতা IPA লিংক SofuTest-এ পাঠায়। সার্টিফিকেট ও সাইনিং থাকে নেটিভ অ্যাপে।",
		"Where can I find updates?": "আপডেট কোথায় পাব?",
		"The version badge and download button follow the latest GitHub release.":
			"ভার্সন ব্যাজ ও ডাউনলোড বোতামে সর্বশেষ GitHub রিলিজের তথ্য থাকে।",
		"Make room for": "নতুন কিছুর জন্য",
		"something good.": "জায়গা রাখুন।",
		"Made by Iyan Mahbub.": "তৈরি করেছেন Iyan Mahbub।",
		"Product preview": "পণ্যের প্রিভিউ",
		"Close preview": "প্রিভিউ বন্ধ করুন",
		"SofuTest · interactive UI concept":
			"SofuTest · ইন্টার‌্যাক্টিভ ডিজাইন প্রিভিউ",
		"SofuTest • Developed by Iyan Mahbub":
			"SofuTest • নির্মাতা Iyan Mahbub",
		"Open your app — SofuTest": "আপনার অ্যাপ খুলুন — SofuTest",
		"CONTINUE ON YOUR iPHONE": "iPHONE-এ চালিয়ে যান",
		"Ready when": "আপনি প্রস্তুত হলেই",
		"you are.": "আমরাও প্রস্তুত।",
		"Open in SofuTest.": "SofuTest-এ খুলুন।",
		"Preparing your IPA link…": "আপনার IPA লিংক তৈরি হচ্ছে…",
		"Web Signer — SofuTest": "ওয়েব সাইনার — SofuTest",
		"WEB SIGNER / NATIVE HANDOFF": "ওয়েব সাইনার / নেটিভ অ্যাপে পাঠান",
		"Your IPA.": "আপনার IPA।",
		"Your signature.": "আপনার সিগনেচার।",
		"Start with a link. Finish in SofuTest.":
			"লিংক দিয়ে শুরু। SofuTest-এ শেষ।",
		"Signing and certificates stay on your iPhone.":
			"সাইনিং ও সার্টিফিকেট আপনার iPhone-এই থাকে।",
		"01 / CHOOSE AN IPA": "০১ / IPA বেছে নিন",
		"Continue ↗": "এগিয়ে যান ↗",
		"Use a direct HTTPS link to an IPA you want to install.":
			"যে IPA ইনস্টল করবেন, সেটির সরাসরি HTTPS লিংক দিন।",
		"02 / OPEN ON YOUR iPHONE": "০২ / iPHONE-এ খুলুন",
		"Open in SofuTest ↗": "SofuTest-এ খুলুন ↗",
		"Open SofuTest ↗": "SofuTest খুলুন ↗",
		"Copy handoff link": "অ্যাপে পাঠানোর লিংক কপি করুন",
		"Already have the file?": "ফাইল আগে থেকেই আছে?",
		"In Files, share your IPA to SofuTest or import it from Library.":
			"Files থেকে IPA SofuTest-এ শেয়ার করুন, অথবা Library থেকে ইমপোর্ট করুন।",
		"Need SofuTest first? →": "আগে SofuTest দরকার? →",
		"Workspace — SofuTest": "ওয়ার্কস্পেস — SofuTest",
		"YOUR WORKSPACE": "আপনার ওয়ার্কস্পেস",
		"A good start.": "শুরু হোক ভালোভাবে।",
		"All together.": "সব একসাথে।",
		"Get set up. Bring an IPA. Add a source.":
			"সেটআপ করুন। IPA আনুন। সোর্স যোগ করুন।",
		"YOUR SETUP / SAVED IN THIS BROWSER":
			"আপনার সেটআপ / এই ব্রাউজারেই সেভ থাকে",
		"Check your release’s device requirements":
			"রিলিজের ডিভাইস সমর্থন দেখুন",
		"Install SofuTest": "SofuTest ইনস্টল করুন",
		"Prepare your signing identity": "সাইনিং পরিচয় প্রস্তুত করুন",
		"Check pairing and network requirements":
			"পেয়ারিং ও নেটওয়ার্কের প্রয়োজনীয়তা দেখুন",
		"Keep a backup and a renewal plan":
			"ব্যাকআপ ও নবায়নের পরিকল্পনা রাখুন",
		"Reset checklist ↺": "চেকলিস্ট রিসেট করুন ↺",
		"CONTINUE IN THE APP": "অ্যাপে চালিয়ে যান",
		"What would you like to open?": "কী খুলতে চান?",
		"IPA download link": "IPA ডাউনলোডের লিংক",
		"App source URL": "অ্যাপ সোর্সের লিংক",
		"HTTPS URL": "HTTPS লিংক",
		"Prepare link ↗": "লিংক তৈরি করুন ↗",
		"Back to installation →": "ইনস্টল পাতায় ফিরুন →",
		"Create a weekly reminder to review signing expiry.":
			"সাইনিংয়ের মেয়াদ দেখার জন্য সাপ্তাহিক রিমাইন্ডার তৈরি করুন।",
		"In Shortcuts, add a URL action with sofutest://refresh, followed by Open URLs.":
			"Shortcuts-এ URL অ্যাকশনে sofutest://refresh দিন, তারপর Open URLs যোগ করুন।",
		"Use a Time of Day personal automation to run the shortcut. This checks source updates; it does not renew signing profiles.":
			"Time of Day অটোমেশন দিয়ে শর্টকাট চালান। এটি সোর্সের আপডেট দেখে; সাইনিং প্রোফাইল নবায়ন করে না।",
		"Paste a direct HTTPS IPA link below and copy the action URL.":
			"নিচে সরাসরি HTTPS IPA লিংক দিয়ে অ্যাকশন লিংক কপি করুন।",
		"In Shortcuts, add URL and Open URLs actions. Paste the copied URL.":
			"Shortcuts-এ URL ও Open URLs অ্যাকশন যোগ করুন। কপি করা লিংক বসান।",
		"Name it SofuTest. Run it, then complete signing inside the app.":
			"নাম দিন SofuTest। চালিয়ে অ্যাপের ভেতরে সাইনিং শেষ করুন।",
		"Create a shortcut and enable Show in Share Sheet. Accept URLs.":
			"শর্টকাট তৈরি করে Show in Share Sheet চালু করুন। ইনপুট হিসেবে URLs নিন।",
		"Add URL Encode for Shortcut Input, then Text: sofutest://install?url= followed by the encoded input. Finish with Open URLs.":
			"Shortcut Input-এর জন্য URL Encode দিন। তারপর Text-এ sofutest://install?url= লিখে এনকোড করা ইনপুট যোগ করুন। শেষে Open URLs দিন।",
		"For a local IPA, use Files → Share → SofuTest, or import it in Library.":
			"লোকাল IPA হলে Files → Share → SofuTest ব্যবহার করুন, অথবা Library থেকে ইমপোর্ট করুন।",
		"JIT needs a compatible running app, signing identity, pairing and debugger transport.":
			"JIT-এর জন্য উপযুক্ত চলমান অ্যাপ, সাইনিং পরিচয়, পেয়ারিং ও ডিবাগার ট্রান্সপোর্ট লাগবে।",
		"No native debugger adapter is linked in this build. This request will not enable JIT.":
			"এই বিল্ডে নেটিভ ডিবাগার অ্যাডাপ্টার নেই। এই অনুরোধে JIT চালু হবে না।",
		"A bundle-ID URL only opens the app’s confirmation flow. It does not launch or debug a process by itself.":
			"বান্ডেল আইডির লিংক শুধু অ্যাপের অনুমোদনের ধাপ খোলে। নিজে থেকে কোনো প্রসেস চালু বা ডিবাগ করে না।",
		"Enter a valid bundle identifier.": "সঠিক বান্ডেল আইডি দিন।",
		"Enter an HTTPS link without credentials.":
			"ইউজারনেম বা পাসওয়ার্ড ছাড়া HTTPS লিংক দিন।",
		"Action ready. Add it to URL → Open URLs in Shortcuts.":
			"অ্যাকশন প্রস্তুত। Shortcuts-এর URL → Open URLs-এ যোগ করুন।",
		"Action URL copied.": "অ্যাকশন লিংক কপি হয়েছে।",
		"Copy is unavailable in this browser.":
			"এই ব্রাউজারে কপি করা যাচ্ছে না।",
		"Command copied.": "কমান্ড কপি হয়েছে।",
		"Copy the command from the terminal card.":
			"টার্মিনাল কার্ড থেকে কমান্ডটি কপি করুন।",
		"Explore the latest release": "সর্বশেষ রিলিজ দেখুন",
		"Signed release ready. Continue in Safari.":
			"সাইন করা রিলিজ প্রস্তুত। Safari-তে এগিয়ে যান।",
		"Direct Install is not ready. Use the Computer tab for the latest release.":
			"সরাসরি ইনস্টল প্রস্তুত নয়। সর্বশেষ রিলিজের জন্য কম্পিউটার ট্যাব দেখুন।",
		"No matches. Try another name or category.":
			"মিল পাওয়া যায়নি। অন্য নাম বা ক্যাটাগরি দিয়ে খুঁজুন।",
		"The collection is offline. Please try again shortly.":
			"সংগ্রহটি এখন পাওয়া যাচ্ছে না। একটু পরে আবার দেখুন।",
		GET: "নিন",
		Latest: "সর্বশেষ",
		"Local collection": "স্থানীয় সংগ্রহ",
		"Ready. SofuTest will open the download for signing.":
			"প্রস্তুত। সাইনিংয়ের জন্য SofuTest ডাউনলোডটি খুলবে।",
		"Handoff link copied.": "অ্যাপে পাঠানোর লিংক কপি হয়েছে।",
		"Tap below to send this IPA to your iPhone workspace.":
			"IPA আপনার iPhone-এর ওয়ার্কস্পেসে পাঠাতে নিচে চাপুন।",
		"This link needs a valid HTTPS download URL.":
			"এখানে সঠিক HTTPS ডাউনলোড লিংক লাগবে।",
		"Open your workspace to import an IPA.":
			"IPA ইমপোর্ট করতে আপনার ওয়ার্কস্পেস খুলুন।",
		"Your link is ready. Tap below to continue in SofuTest.":
			"লিংক প্রস্তুত। SofuTest-এ এগোতে নিচে চাপুন।",
		"Good morning.": "শুভ সকাল।",
		"YOUR iPHONE": "আপনার iPHONE",
		"MADE FOR YOUR iPHONE": "আপনার iPHONE-এর জন্য",
		"A little more": "আরও কিছু",
		"possibility.": "করার সুযোগ।",
		"Find something worth installing.": "কাজে লাগবে এমন অ্যাপ খুঁজুন।",
		"Explore the Store ↗": "স্টোর ঘুরে দেখুন ↗",
		"YOUR LIBRARY": "আপনার লাইব্রেরি",
		"apps, all together": "সব অ্যাপ একসাথে",
		"SIGNING IDENTITY": "সাইনিং পরিচয়",
		"ready for your next IPA": "পরের IPA-এর জন্য প্রস্তুত",
		"Quick actions": "দ্রুত কাজ",
		"See all ↗": "সব দেখুন ↗",
		"See all": "সব দেখুন",
		"Import an IPA": "IPA ইমপোর্ট",
		"Choose from Files": "Files থেকে বেছে নিন",
		ADD: "যোগ",
		"Manage your identities": "পরিচয় পরিচালনা করুন",
		VIEW: "দেখুন",
		"DISCOVER SOMETHING NEW": "নতুন কিছু খুঁজে নিন",
		"The Store.": "স্টোর।",
		Today: "আজ",
		Apps: "অ্যাপ",
		Sources: "সোর্স",
		"THE DAILY COLLECTION": "আজকের সংগ্রহ",
		"Small apps.": "ছোট অ্যাপ।",
		"Big possibilities.": "অনেক সম্ভাবনা।",
		"Curate a Home Screen that’s yours.": "নিজের মতো হোম স্ক্রিন সাজান।",
		"Explore the collection ↗": "সংগ্রহ ঘুরে দেখুন ↗",
		"Made for your everyday": "প্রতিদিনের জন্য তৈরি",
		"Explore your sources": "আপনার সোর্স ঘুরে দেখুন",
		"Fresh picks from your catalog": "ক্যাটালগের নতুন বাছাই",
		"A place to play": "খেলার জায়গা",
		"Your games, collected": "সব গেম একসাথে",
		"A little utility": "দরকারি একটি টুল",
		"Something for every day": "প্রতিদিনের কাজে",
		"YOUR COLLECTION": "আপনার সংগ্রহ",
		"My Apps.": "আমার অ্যাপ।",
		"⌕ Search your library": "⌕ লাইব্রেরিতে খুঁজুন",
		Signed: "সাইন করা",
		Imported: "ইমপোর্ট করা",
		"In your library": "আপনার লাইব্রেরিতে",
		"Your everyday workspace": "প্রতিদিনের ওয়ার্কস্পেস",
		"Daily collection": "প্রতিদিনের সংগ্রহ",
		"Imported · ready to sign": "ইমপোর্ট করা · সাইনের জন্য প্রস্তুত",
		"Weekend sounds": "ছুটির দিনের সুর",
		"Personal library": "ব্যক্তিগত লাইব্রেরি",
		"Pocket arcade": "পকেট আর্কেড",
		"More ways to launch": "চালু করার আরও উপায়",
		"YOUR APPS, ORGANIZED": "আপনার অ্যাপ, গুছিয়ে রাখা",
		"Room for": "জায়গা আছে",
		"your favorites.": "আপনার পছন্দের অ্যাপের।",
		"Import. Sign. Make it your own.":
			"ইমপোর্ট করুন। সাইন করুন। নিজের মতো সাজান।",
		"SIGNING & IDENTITIES": "সাইনিং ও পরিচয়",
		"Certificates.": "সার্টিফিকেট।",
		"PERSONAL SIGNING IDENTITY": "ব্যক্তিগত সাইনিং পরিচয়",
		"Your certificate.": "আপনার সার্টিফিকেট।",
		"Manage identities on your device": "ডিভাইসেই পরিচয় পরিচালনা করুন",
		"Identity workspace": "পরিচয়ের ওয়ার্কস্পেস",
		"Your signing setup": "আপনার সাইনিং সেটআপ",
		"Manage ↗": "পরিচালনা করুন ↗",
		"Developer signing account": "ডেভেলপার সাইনিং অ্যাকাউন্ট",
		"Import certificate": "সার্টিফিকেট ইমপোর্ট",
		".p12 + provisioning profile": ".p12 ও প্রভিশনিং প্রোফাইল",
		"Certificate status": "সার্টিফিকেটের অবস্থা",
		"Check the published report": "প্রকাশিত রিপোর্ট দেখুন",
		"Signing identities, profiles and certificate details. Together in one place.":
			"সাইনিং পরিচয়, প্রোফাইল ও সার্টিফিকেটের তথ্য। সব এক জায়গায়।",
		"ON-DEVICE SIGNING": "ডিভাইসেই সাইনিং",
		"Make it yours.": "নিজের মতো করুন।",
		"Your next app.ipa": "আপনার পরের অ্যাপ.ipa",
		"Signing identity": "সাইনিং পরিচয়",
		"Choose a certificate": "সার্টিফিকেট বেছে নিন",
		SELECT: "বাছাই",
		"Bundle settings": "বান্ডেলের সেটিংস",
		"Name, identifier & icon": "নাম, আইডি ও আইকন",
		EDIT: "বদলান",
		"Signing preset": "সাইনিং প্রিসেট",
		"Your preferred options": "আপনার পছন্দের অপশন",
		"Sign IPA ↗": "IPA সাইন করুন ↗",
		"Import a file. Choose your identity. Sign on your iPhone.":
			"ফাইল আনুন। পরিচয় বেছে নিন। iPhone-এই সাইন করুন।",
	};

	const reverse = new Map(
		Object.entries(dictionary).map(([en, bn]) => [bn, en]),
	);
	const texts = new WeakMap(),
		attributes = new WeakMap();
	const normalize = (value) => value.replace(/\s+/g, " ").trim();
	let language = "en";
	try {
		language =
			localStorage.getItem("sofutest-language") === "bn" ? "bn" : "en";
	} catch {}
	const digits = (value) =>
		String(value).replace(/\d/g, (d) => "০১২৩৪৫৬৭৮৯"[Number(d)]);
	function english(value) {
		return reverse.get(normalize(value)) || value;
	}
	function translated(value) {
		if (language === "bn") {
			const plain = normalize(value);
			if (plain.startsWith("Scheduled check in "))
				return plain
					.replace("Scheduled check in ", "পরের নির্ধারিত পরীক্ষা ")
					.replace(
						" · timing is not guaranteed",
						" · সময় নিশ্চিত নয়",
					);
			if (plain.startsWith("OCSP · "))
				return plain
					.replace("Unknown", "অজানা")
					.replace("Unavailable", "পাওয়া যাচ্ছে না")
					.replace("Stale / unverified", "পুরোনো / যাচাই হয়নি")
					.replace("Reported valid", "রিপোর্ট অনুযায়ী বৈধ")
					.replace("Reported revoked", "রিপোর্ট অনুযায়ী বাতিল");
			if (/^\d+ firmware releases · /.test(plain))
				return plain.replace(
					"firmware releases",
					"টি ফার্মওয়্যার রিলিজ",
				);
		}

		const key = normalize(value);
		if (dictionary[key])
			return value.replace(value.trim(), dictionary[key]);
		let match;
		if ((match = key.match(/^(.+?) · Now available$/)))
			return `${match[1]} · এখন পাওয়া যাচ্ছে`;
		if ((match = key.match(/^Certificate · (.+)$/)))
			return `সার্টিফিকেট · ${{ Unknown: "অজানা", Unavailable: "পাওয়া যায়নি", "Stale / unverified": "পুরোনো / যাচাই হয়নি", "Reported valid": "রিপোর্ট অনুযায়ী বৈধ", "Reported revoked": "রিপোর্ট অনুযায়ী বাতিল" }[match[1]] || match[1]}`;
		if ((match = key.match(/^(\d+) apps?( · (.+))?$/)))
			return `${digits(match[1])}টি অ্যাপ${match[3] ? " · " + (dictionary[match[3]] || match[3]) : ""}`;
		if ((match = key.match(/^(\d+) of 5 steps complete$/)))
			return `৫টি ধাপের মধ্যে ${digits(match[1])}টি শেষ`;
		if ((match = key.match(/^Get (.+) in SofuTest$/)))
			return `${match[1]} SofuTest-এ নিন`;
		if ((match = key.match(/^Download (.+) IPA$/)))
			return `${match[1]} IPA ডাউনলোড করুন`;
		if ((match = key.match(/^Theme: (auto|light|dark)\. Change theme$/)))
			return `থিম: ${{ auto: "স্বয়ংক্রিয়", light: "হালকা", dark: "গাঢ়" }[match[1]]}। থিম বদলান`;
		if ((match = key.match(/^Theme: (auto|light|dark)$/)))
			return `থিম: ${{ auto: "স্বয়ংক্রিয়", light: "হালকা", dark: "গাঢ়" }[match[1]]}`;
		if ((match = key.match(/^(.+?)(\s*[↗↓→↺])$/)) && dictionary[match[1]])
			return dictionary[match[1]] + match[2];
		return value;
	}
	function remember(current, saved) {
		if (saved && current === saved.last) return saved.source;
		return english(current);
	}
	function translate(root = document.body) {
		if (!root) return;
		const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
		const nodes = [];
		if (root.nodeType === Node.TEXT_NODE) nodes.push(root);
		while (walker.nextNode()) nodes.push(walker.currentNode);
		for (const node of nodes) {
			if (
				!node.nodeValue.trim() ||
				node.parentElement?.closest(
					"script,style,code,pre,[data-language],[data-no-i18n]",
				)
			)
				continue;
			const source = remember(node.nodeValue, texts.get(node));
			const result = language === "bn" ? translated(source) : source;
			texts.set(node, { source, last: result });
			if (node.nodeValue !== result) node.nodeValue = result;
		}
		const elements = [
			...(root.querySelectorAll?.(
				"[placeholder],[aria-label],[title],[alt]",
			) || []),
		];
		if (root.nodeType === Node.ELEMENT_NODE) elements.push(root);
		for (const element of elements) {
			if (element.closest("[data-language],[data-no-i18n]")) continue;
			let saved = attributes.get(element);
			if (!saved) {
				saved = new Map();
				attributes.set(element, saved);
			}
			for (const key of ["placeholder", "aria-label", "title", "alt"]) {
				if (!element.hasAttribute(key)) continue;
				const current = element.getAttribute(key),
					source = remember(current, saved.get(key));
				const result = language === "bn" ? translated(source) : source;
				saved.set(key, { source, last: result });
				if (current !== result) element.setAttribute(key, result);
			}
		}
	}
	function setLanguage(value) {
		language = value === "bn" ? "bn" : "en";
		document.documentElement.lang = language;
		document
			.querySelectorAll("[data-language]")
			.forEach((button) =>
				button.setAttribute(
					"aria-pressed",
					String(button.dataset.language === language),
				),
			);
		translate(document.documentElement);
		try {
			localStorage.setItem("sofutest-language", language);
		} catch {}
		document.dispatchEvent(
			new CustomEvent("sofutest:language", { detail: language }),
		);
	}
	window.SofuLanguage = {
		text: (value) => (language === "bn" ? translated(value) : value),
		translate,
		setLanguage,
		get language() {
			return language;
		},
	};
	document
		.querySelectorAll("[data-language]")
		.forEach((button) =>
			button.addEventListener("click", () =>
				setLanguage(button.dataset.language),
			),
		);
	setLanguage(language);
	let pending = new Set(),
		scheduled = false;
	const observer = new MutationObserver((records) => {
		records.forEach((record) =>
			pending.add(
				record.target.nodeType === Node.TEXT_NODE
					? record.target.parentElement
					: record.target,
			),
		);
		if (scheduled) return;
		scheduled = true;
		requestAnimationFrame(() => {
			scheduled = false;
			const roots = pending;
			pending = new Set();
			roots.forEach((root) => {
				if (root?.isConnected) translate(root);
			});
		});
	});
	observer.observe(document.body, {
		childList: true,
		subtree: true,
		characterData: true,
		attributes: true,
		attributeFilter: ["placeholder", "aria-label", "title", "alt"],
	});
})();
