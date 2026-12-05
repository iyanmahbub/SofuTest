"use strict";
(() => {
	const originals = {
		3105: "072525be4e3c136a.webp",
		Aidoku: "8cce62b2520f6ed0.webp",
		AirTroller: "e2c5dc1f2ba5d544.webp",
		"Animation Speed": "ccdb6d600214040d.webp",
		AnimeGen: "15300580855ac729.webp",
		"Anx Reader": "37e037af0c4d68fc.webp",
		AnymeX: "e91c1f440c656270.webp",
		Apollo: "a18eb0ce61664b1f.webp",
		"AppStore++": "69f753736930e3cb.webp",
		"Battery Info": "9000b4556543fdc4.webp",
		Battman: "74d2c2a1446f407f.webp",
		BHInstagram: "5eb8151d1060ee30.webp",
		BHTwitter: "6c224403b5625ce4.webp",
		BlueWallet: "90d2b70014e75d01.webp",
		Bootstrap: "0d8d40732922f258.webp",
		ByeTunes: "b68589d37dabd8d1.webp",
		CAPerfHUD: "3eea53afe259fb95.webp",
		CarTube: "6054c69d732b56f5.webp",
		"Cercube for YouTube": "25c25da7fe6bbe82.webp",
		Chan: "f2bfd2aeb73aeb8f.webp",
		Chatsen: "bdb34e154a8f273f.webp",
		Conduit: "64063da55ca0bb3d.webp",
		"Cosmos Music Player": "94c930dd71cb9baf.webp",
		Cowabunga: "6acf466098e8b475.webp",
		Delta: "903e2039f3ea9047.webp",
		DolphiniOS: "d391204509509f6c.webp",
		Dopamine: "da58ebc15beaca63.webp",
		"Dopamine (RootHide)": "f6da59a75a285128.webp",
		DynamicCow: "9a73e450efd8d4f2.webp",
		Eclipse: "54206d1b45a42f17.webp",
		EnableQUIC: "cac3ee00c1481283.webp",
		EscapeOS: "ead0d0bf6d07a90b.webp",
		Feather: "2c9abc311b6e52db.webp",
		Fladder: "925db425628282d4.webp",
		Glow: "35ea27236a6f148e.webp",
		Gopeed: "72e68a2df1ed7264.webp",
		Hanami: "4a2fc135ec50917c.webp",
		Helium: "80ff32d1b7cf22ac.webp",
		"iMe MxGram": "c32474c0d1e5872d.webp",
		"Infuse Plus": "f8eab6ad2b2a3d32.webp",
		iNKillerPlus: "5eb8151d1060ee30.webp",
		iQFace: "35ea27236a6f148e.webp",
		iSH: "fa63f2908c04c5c9.webp",
		iTorrent: "6a1e8895c8d26fe9.webp",
		iTransmission: "b4fd79e88b9ed3d2.webp",
		Jellify: "8e766fe07b229228.webp",
		JellyBook: "77c52542b143091d.webp",
		Ksign: "ee38571e27147e3f.webp",
		Lara: "f1d87486a14e1f90.webp",
		LiveContainer: "livecontainer-1024.png",
		MAME4iOS: "efa96e70fa04ee5b.webp",
		Mangayomi: "cc9d515c2f23a44a.webp",
		"Manic EMU": "6e594f9227fbf987.webp",
		MaxMusic: "80843880e4a43e97.webp",
		MaxTube: "87d05cb3db47da93.webp",
		"Messenger Flow": "551b425b4bcc5139.webp",
		"Mini vMac": "fc3d39c1036c9924.webp",
		Monal: "965d08e60ed3384a.webp",
		Mornye: "d8c7e7b9244876f7.webp",
		MSGPlusX: "551b425b4bcc5139.webp",
		MuffinStore: "9e2cf4673535cf6b.webp",
		Mugunghwa: "e5639a0c1a66b0f1.webp",
		NeoFreeBird: "25839ed929f4d8b7.webp",
		NexaSC: "63290d4b5db70823.webp",
		Nicegram: "2e457f65d2619ad7.webp",
		Nuvio: "8a55ab66f636e6cc.webp",
		Odyssey: "e06c6e8f86513486.webp",
		"Onion Browser": "6e399627972b90f5.webp",
		"Onside TV": "ca1da81fbeb68b74.webp",
		Orbot: "7248c3193943d022.webp",
		Otraku: "b138af8667a7633c.webp",
		PikaTorrent: "a04a383651cbc162.webp",
		"Pocket Poster": "241ae00a66bcc9dc.webp",
		PPSSPP: "68815d92fa6d319d.webp",
		Provenance: "92e4f091184c5a2b.webp",
		PureKFD: "8f081de1382920db.webp",
		qBitConnect: "314745e6f31eadc9.webp",
		qBitControl: "325992924b223225.webp",
		qBitController: "c5bb2af9859a859a.webp",
		RainTweak: "51e4d166da10a2cc.webp",
		RedditFilter: "a501883c4e2288e0.webp",
		Reynard: "7dbca61d7608b6b0.webp",
		RyukGram: "5eb8151d1060ee30.webp",
		"RyukGram (IG 410)": "5eb8151d1060ee30.webp",
		"RyukGram Side by Side": "5eb8151d1060ee30.webp",
		Saber: "9bd1f243c896a7e6.webp",
		SameBoy: "9687142a1cc027df.webp",
		SecondHand: "766954d0110b2ce0.webp",
		Serotonin: "d7743b2d95e5b736.webp",
		SideStore: "fe5dc8d3abbb3f59.webp",
		SNMessenger: "551b425b4bcc5139.webp",
		Sora: "2a023d6319b5e3d9.webp",
		Sparkle: "5eb8151d1060ee30.webp",
		Spotube: "46b7cfcfa550b5f5.webp",
		StatusMagic: "c6bca32f1213702e.webp",
		StikDebug: "b2c1ba852ebcd057.webp",
		StikNES: "176b7a7411959d53.webp",
		Streamyfin: "65e1861139c4e399.webp",
		Swiftgram: "6ca23ab0914bcbe1.webp",
		Synkplay: "3040b2e98ce670cd.webp",
		"Table Habit": "ee4156575e2c2ddb.webp",
		Taurine: "daba2b1207f3d2c3.webp",
		"Telegram MxGram": "f25f53c69413cd8c.webp",
		ThreadSaver: "344f7a34ad5f76df.webp",
		Thunder: "7f177be95f2b577e.webp",
		TrollFools: "5030c7824878c669.webp",
		TrollInstallerX: "a405efaaf2d79b1e.webp",
		TTKillerPlus: "39c8ce2bde41d53e.webp",
		"Turrit MxGram": "b8988a107a039bc0.webp",
		TwitchAdBlock: "249565ede0366561.webp",
		unc0ver: "37df18fb181512c1.webp",
		uProVid: "25c25da7fe6bbe82.webp",
		UTM: "0f6715d06a0c82ac.webp",
		uYouEnhanced: "be670188c452d6ef.webp",
		VCMI: "1b49596b7e44ce2c.webp",
		VibeContainers: "cdd8e1d09dc01ce4.webp",
		Voyager: "dc0f73d7e61bf665.webp",
		WDBFontOverwrite: "fbbf46492243472f.webp",
		Winston: "797dec3fae87dbf8.webp",
		XeniOS: "c24751d835ab5e63.webp",
		Yattee: "8f5aa67b545d792f.webp",
		YouMod: "25c25da7fe6bbe82.webp",
		YouPro: "25c25da7fe6bbe82.webp",
		"YouTube Plus": "25c25da7fe6bbe82.webp",
		YTKACE: "25c25da7fe6bbe82.webp",
		YTKillerPlus: "25c25da7fe6bbe82.webp",
		YTMusicUltimate: "3d56cd468cfacadf.webp",
		Zeus: "4fe07bc5e03afc54.webp",
		"LiveContainer + SideStore": "2e727865da55f0ac.webp",
	};
	const ns = "http://www.w3.org/2000/svg";
	function monogram(name) {
		const svg = document.createElementNS(ns, "svg"),
			rect = document.createElementNS(ns, "rect"),
			text = document.createElementNS(ns, "text");
		const value = String(name || "App");
		const hue = Array.from(value).reduce(
			(hash, character) => (hash * 31 + character.codePointAt(0)) % 360,
			0,
		);
		svg.setAttribute("viewBox", "0 0 100 100");
		svg.setAttribute("aria-hidden", "true");
		rect.setAttribute("width", "100");
		rect.setAttribute("height", "100");
		rect.setAttribute("rx", "22.5");
		rect.setAttribute("fill", `hsl(${hue} 32% 24%)`);
		text.setAttribute("x", "50");
		text.setAttribute("y", "52");
		text.setAttribute("dy", ".32em");
		text.setAttribute("text-anchor", "middle");
		text.setAttribute("fill", "#fff");
		text.setAttribute("font-family", "system-ui, sans-serif");
		text.setAttribute("font-size", "34");
		text.setAttribute("font-weight", "600");
		text.textContent = (value.match(/[\p{L}\p{N}]/gu) || ["S"])
			.slice(0, 2)
			.join("")
			.toUpperCase();
		svg.append(rect, text);
		return svg;
	}
	function load(image, app, fallback) {
		const cached = Object.hasOwn(originals, app.name)
			? originals[app.name]
			: null;
		const original =
			app.name === "Zeus"
				? "https://getzeus.app/icon-192.png"
				: window.SofuPortal.httpsURL(app.icon)?.href;
		const urls = [
			...new Set(
				[
					original,
					app.name === "Zeus"
						? "https://getzeus.app/zeus-mark.svg"
						: null,
					cached
						? new URL(
								"./assets/app-icons/" + cached,
								document.baseURI,
							).href
						: null,
				].filter(Boolean),
			),
		];
		let index = 0;
		image.style.backgroundImage = `url("data:image/svg+xml,${encodeURIComponent(new XMLSerializer().serializeToString(monogram(app.name)))}")`;
		image.style.backgroundSize = "cover";
		image.alt = "";
		image.referrerPolicy = "no-referrer";
		image.onerror = () => {
			if (index < urls.length) image.src = urls[index++];
			else {
				image.onerror = null;
				fallback();
			}
		};
		if (urls.length) image.src = urls[index++];
		else fallback();
	}
	window.SofuIcons = { load, monogram };
	document.querySelectorAll("[data-app-icon]").forEach((host) => {
		const image = document.createElement("img");
		image.width = 64;
		image.height = 64;
		host.append(image);
		load(image, { name: host.dataset.appIcon }, () =>
			image.replaceWith(monogram(host.dataset.appIcon)),
		);
	});
})();
