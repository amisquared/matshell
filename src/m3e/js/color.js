// Perceptual palette generation for Material 3 Expressive.
//
// The library uses OKLCH instead of HCT to keep the implementation small and
// dependency-free. Tones are still expressed on the 0-100 Material scale.
//
// This file is original work; no external color library is bundled.

.pragma library

var PI = Math.PI;

function clamp(value, low, high) {
	return Math.max(low, Math.min(high, value));
}

function parseHex(hex) {
	if (hex && typeof hex === "object" &&
			hex.r !== undefined && hex.g !== undefined &&
			hex.b !== undefined) {
		return { r: hex.r, g: hex.g, b: hex.b };
	}
	if (typeof hex !== "string")
		return { r: 0.42, g: 0.31, b: 0.64 };
	var text = hex.trim();
	if (text.charAt(0) === "#")
		text = text.substring(1);
	if (text.length === 3)
		text = text.charAt(0) + text.charAt(0) +
			text.charAt(1) + text.charAt(1) +
			text.charAt(2) + text.charAt(2);
	if (text.length !== 6 && text.length !== 8)
		return { r: 0.42, g: 0.31, b: 0.64 };
	var value = parseInt(text.substring(0, 6), 16);
	if (isNaN(value))
		return { r: 0.42, g: 0.31, b: 0.64 };
	return {
		r: ((value >> 16) & 255) / 255,
		g: ((value >> 8) & 255) / 255,
		b: (value & 255) / 255
	};
}

function toHex(rgb) {
	function channel(value) {
		var v = Math.round(clamp(value, 0, 1) * 255);
		var text = v.toString(16);
		return text.length === 1 ? "0" + text : text;
	}
	return "#" + channel(rgb.r) + channel(rgb.g) + channel(rgb.b);
}

function toLinear(value) {
	return value <= 0.04045 ?
		value / 12.92 :
		Math.pow((value + 0.055) / 1.055, 2.4);
}

function toSrgb(value) {
	return value <= 0.0031308 ?
		12.92 * value :
		1.055 * Math.pow(value, 1 / 2.4) - 0.055;
}

function rgbToOklab(rgb) {
	var r = toLinear(rgb.r);
	var g = toLinear(rgb.g);
	var b = toLinear(rgb.b);

	var l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b;
	var m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b;
	var s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b;

	l = Math.cbrt(l);
	m = Math.cbrt(m);
	s = Math.cbrt(s);

	return {
		L: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
		a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
		b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
	};
}

function oklabToRgb(lab) {
	var l = lab.L + 0.3963377774 * lab.a + 0.2158037573 * lab.b;
	var m = lab.L - 0.1055613458 * lab.a - 0.0638541728 * lab.b;
	var s = lab.L - 0.0894841775 * lab.a - 1.2914855480 * lab.b;

	l = l * l * l;
	m = m * m * m;
	s = s * s * s;

	var r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s;
	var g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s;
	var b = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s;

	return {
		r: toSrgb(r),
		g: toSrgb(g),
		b: toSrgb(b)
	};
}

function rgbToOklch(rgb) {
	var lab = rgbToOklab(rgb);
	var chroma = Math.sqrt(lab.a * lab.a + lab.b * lab.b);
	var hue = Math.atan2(lab.b, lab.a) * 180 / PI;
	if (hue < 0)
		hue += 360;
	return {
		L: lab.L,
		C: chroma,
		h: hue
	};
}

function inGamut(rgb) {
	return rgb.r >= -0.0001 && rgb.r <= 1.0001 &&
		rgb.g >= -0.0001 && rgb.g <= 1.0001 &&
		rgb.b >= -0.0001 && rgb.b <= 1.0001;
}

function oklchToRgb(L, C, hue) {
	var radians = hue * PI / 180;
	var a = C * Math.cos(radians);
	var b = C * Math.sin(radians);
	var rgb = oklabToRgb({ L: L, a: a, b: b });
	if (inGamut(rgb)) {
		return {
			r: clamp(rgb.r, 0, 1),
			g: clamp(rgb.g, 0, 1),
			b: clamp(rgb.b, 0, 1)
		};
	}

	var low = 0;
	var high = C;
	var best = oklabToRgb({ L: L, a: 0, b: 0 });
	for (var i = 0; i < 18; i++) {
		var mid = (low + high) / 2;
		var candidate = oklabToRgb({
			L: L,
			a: mid * Math.cos(radians),
			b: mid * Math.sin(radians)
		});
		if (inGamut(candidate)) {
			low = mid;
			best = candidate;
		} else {
			high = mid;
		}
	}
	return {
		r: clamp(best.r, 0, 1),
		g: clamp(best.g, 0, 1),
		b: clamp(best.b, 0, 1)
	};
}

function toneToLightness(tone) {
	var lstar = clamp(tone, 0, 100);
	var y = lstar > 8 ? Math.pow((lstar + 16) / 116, 3) : lstar / 903.3;
	return Math.cbrt(y);
}

var cache = {};

function tone(palette, value) {
	var v = Math.round(clamp(value, 0, 100));
	var key = palette.h.toFixed(2) + ":" + palette.c.toFixed(4) + ":" + v;
	if (cache[key] !== undefined)
		return cache[key];
	var hex = toHex(oklchToRgb(toneToLightness(v), palette.c, palette.h));
	cache[key] = hex;
	return hex;
}

function palette(hue, chroma) {
	return {
		h: ((hue % 360) + 360) % 360,
		c: Math.max(0, chroma)
	};
}

function makePalettes(seedHex) {
	var source = rgbToOklch(parseHex(seedHex));
	var chroma = source.C;
	var hue = source.h;
	var primary = palette(hue, clamp(chroma * 1.25, 0.105, 0.205));
	var secondary = palette(hue, clamp(chroma * 0.52, 0.042, 0.095));
	var tertiary = palette(hue + 62, clamp(chroma * 0.90, 0.085, 0.175));
	var neutral = palette(hue, 0.006);
	var neutralVariant = palette(hue, 0.019);
	var error = palette(27, 0.165);
	var success = palette(145, 0.165);
	return {
		primary: primary,
		secondary: secondary,
		tertiary: tertiary,
		neutral: neutral,
		neutralVariant: neutralVariant,
		error: error,
		success: success
	};
}

function buildScheme(seedHex, dark, contrastLevel) {
	var palettes = makePalettes(seedHex);
	var p = palettes.primary;
	var s = palettes.secondary;
	var t = palettes.tertiary;
	var n = palettes.neutral;
	var nv = palettes.neutralVariant;
	var e = palettes.error;
	var sp = palettes.success;
	var c = clamp(contrastLevel || 0, 0, 1);

	if (!dark) {
		return {
			primary: tone(p, 40 - 8 * c),
			onPrimary: tone(p, 100),
			primaryContainer: tone(p, 90),
			onPrimaryContainer: tone(p, 10 - 10 * c),
			secondary: tone(s, 40 - 8 * c),
			onSecondary: tone(s, 100),
			secondaryContainer: tone(s, 90),
			onSecondaryContainer: tone(s, 10 - 10 * c),
			tertiary: tone(t, 40 - 8 * c),
			onTertiary: tone(t, 100),
			tertiaryContainer: tone(t, 90),
			onTertiaryContainer: tone(t, 10 - 10 * c),
			error: tone(e, 40 - 8 * c),
			onError: tone(e, 100),
			errorContainer: tone(e, 90),
			onErrorContainer: tone(e, 10 - 10 * c),
			success: tone(sp, 40 - 8 * c),
			onSuccess: tone(sp, 100),
			successContainer: tone(sp, 90),
			onSuccessContainer: tone(sp, 10 - 10 * c),
			background: tone(n, 98),
			onBackground: tone(n, 10 - 10 * c),
			surface: tone(n, 98),
			onSurface: tone(n, 10 - 10 * c),
			surfaceVariant: tone(nv, 90),
			onSurfaceVariant: tone(nv, 30 - 10 * c),
			surfaceTint: tone(p, 40),
			surfaceDim: tone(n, 87),
			surfaceBright: tone(n, 98),
			surfaceContainerLowest: tone(n, 100),
			surfaceContainerLow: tone(n, 96),
			surfaceContainer: tone(n, 94),
			surfaceContainerHigh: tone(n, 92),
			surfaceContainerHighest: tone(n, 90),
			outline: tone(nv, 50 - 10 * c),
			outlineVariant: tone(nv, 80 - 20 * c),
			shadow: "#000000",
			scrim: "#000000",
			inverseSurface: tone(n, 20),
			inverseOnSurface: tone(n, 95),
			inversePrimary: tone(p, 80),
			primaryFixed: tone(p, 90),
			primaryFixedDim: tone(p, 80),
			onPrimaryFixed: tone(p, 10),
			onPrimaryFixedVariant: tone(p, 30),
			secondaryFixed: tone(s, 90),
			secondaryFixedDim: tone(s, 80),
			onSecondaryFixed: tone(s, 10),
			onSecondaryFixedVariant: tone(s, 30),
			tertiaryFixed: tone(t, 90),
			tertiaryFixedDim: tone(t, 80),
			onTertiaryFixed: tone(t, 10),
			onTertiaryFixedVariant: tone(t, 30)
		};
	}

	return {
		primary: tone(p, 80 + 8 * c),
		onPrimary: tone(p, 20 - 10 * c),
		primaryContainer: tone(p, 30),
		onPrimaryContainer: tone(p, 90 + 10 * c),
		secondary: tone(s, 80 + 8 * c),
		onSecondary: tone(s, 20 - 10 * c),
		secondaryContainer: tone(s, 30),
		onSecondaryContainer: tone(s, 90 + 10 * c),
		tertiary: tone(t, 80 + 8 * c),
		onTertiary: tone(t, 20 - 10 * c),
		tertiaryContainer: tone(t, 30),
		onTertiaryContainer: tone(t, 90 + 10 * c),
		error: tone(e, 80 + 8 * c),
		onError: tone(e, 20 - 10 * c),
		errorContainer: tone(e, 30),
		onErrorContainer: tone(e, 90 + 10 * c),
		success: tone(sp, 80 + 8 * c),
		onSuccess: tone(sp, 20 - 10 * c),
		successContainer: tone(sp, 30),
		onSuccessContainer: tone(sp, 90 + 10 * c),
		background: tone(n, 6),
		onBackground: tone(n, 90 + 10 * c),
		surface: tone(n, 6),
		onSurface: tone(n, 90 + 10 * c),
		surfaceVariant: tone(nv, 30),
		onSurfaceVariant: tone(nv, 80 + 10 * c),
		surfaceTint: tone(p, 80),
		surfaceDim: tone(n, 6),
		surfaceBright: tone(n, 24),
		surfaceContainerLowest: tone(n, 4),
		surfaceContainerLow: tone(n, 10),
		surfaceContainer: tone(n, 12),
		surfaceContainerHigh: tone(n, 17),
		surfaceContainerHighest: tone(n, 22),
		outline: tone(nv, 60 + 10 * c),
		outlineVariant: tone(nv, 30 + 20 * c),
		shadow: "#000000",
		scrim: "#000000",
		inverseSurface: tone(n, 90),
		inverseOnSurface: tone(n, 20),
		inversePrimary: tone(p, 40),
		primaryFixed: tone(p, 90),
		primaryFixedDim: tone(p, 80),
		onPrimaryFixed: tone(p, 10),
		onPrimaryFixedVariant: tone(p, 30),
		secondaryFixed: tone(s, 90),
		secondaryFixedDim: tone(s, 80),
		onSecondaryFixed: tone(s, 10),
		onSecondaryFixedVariant: tone(s, 30),
		tertiaryFixed: tone(t, 90),
		tertiaryFixedDim: tone(t, 80),
		onTertiaryFixed: tone(t, 10),
		onTertiaryFixedVariant: tone(t, 30)
	};
}

function scheme(seedHex, dark, contrastLevel) {
	return buildScheme(seedHex, dark === true, contrastLevel || 0);
}

function withAlpha(hex, alpha) {
	var rgb = parseHex(hex);
	return "rgba(" + Math.round(rgb.r * 255) + "," +
		Math.round(rgb.g * 255) + "," +
		Math.round(rgb.b * 255) + "," + clamp(alpha, 0, 1) + ")";
}
