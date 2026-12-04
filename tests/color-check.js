// Run with: node tests/color-check.js

const fs = require("fs");
const path = require("path");
const vm = require("vm");

const source = fs.readFileSync(
	path.join(__dirname, "..", "src", "m3e", "js", "color.js"),
	"utf8").replace(".pragma library", "");

const context = vm.createContext({});
vm.runInContext(source, context);

function assert(condition, message) {
	if (!condition)
		throw new Error(message);
}

function luminance(hex) {
	const value = parseInt(hex.substring(1), 16);
	const channels = [
		(value >> 16) & 255,
		(value >> 8) & 255,
		value & 255
	].map(function(channel) {
		const v = channel / 255;
		return v <= 0.04045 ?
			v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
	});
	return channels[0] * 0.2126 +
		channels[1] * 0.7152 + channels[2] * 0.0722;
}

function contrast(a, b) {
	const first = luminance(a);
	const second = luminance(b);
	return (Math.max(first, second) + 0.05) /
		(Math.min(first, second) + 0.05);
}

const light = context.scheme("#6750A4", false, 0);
const dark = context.scheme("#6750A4", true, 0);
const blue = context.scheme("#0B57D0", false, 0);

assert(/^#[0-9a-f]{6}$/.test(light.primary), "primary is hex");
assert(light.primary !== dark.primary, "light and dark differ");
assert(blue.primary !== light.primary, "seed changes primary");
assert(light.onPrimary !== light.primary, "onPrimary is distinct");
assert(contrast(light.onPrimary, light.primary) >= 4.5,
	"onPrimary contrast");
assert(contrast(dark.onSurface, dark.surface) >= 7,
	"dark onSurface contrast");
assert(contrast(light.onSurface, light.surface) >= 7,
	"light onSurface contrast");
assert(light.surfaceContainerLowest !== light.surfaceContainerHighest,
	"surface containers are distinct");

console.log("color-check: ok");
