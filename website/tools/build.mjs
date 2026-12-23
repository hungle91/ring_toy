// Writes index.html, privacy/, terms/, legal/, sitemap.xml and robots.txt. Run: node website/tools/build.mjs
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import config from "../assets/js/config.js";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const legalSource = join(root, "..", "docs", "legal");
const read = (path) => readFileSync(join(root, path), "utf8");
const write = (path, text) => {
  mkdirSync(dirname(join(root, path)), { recursive: true });
  writeFileSync(join(root, path), text);
};
const fail = (message) => {
  console.error(`build: ${message}`);
  process.exit(1);
};
const escape = (text) =>
  text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

const { languages } = config;
const site = config.siteUrl.replace(/\/$/, "");
const base = languages[0].code;
const texts = Object.fromEntries(
  languages.map(({ code }) => {
    if (!existsSync(join(root, `content/${code}.json`))) fail(`content/${code}.json is missing`);
    return [code, JSON.parse(read(`content/${code}.json`))];
  }),
);
const en = texts[base];
for (const { code } of languages) {
  const missing = Object.keys(en).filter((key) => !texts[code][key]);
  const extra = Object.keys(texts[code]).filter((key) => !(key in en));
  if (missing.length || extra.length) {
    fail(`content/${code}.json does not match ${base}.json. Missing or empty: ${missing.join(", ") || "none"}. Extra: ${extra.join(", ") || "none"}.`);
  }
}

// ---- Pages ----

const usedKeys = new Set();
const text = (key) => {
  if (!(key in en)) fail(`a template uses the unknown key "${key}"`);
  usedKeys.add(key);
  return escape(en[key]);
};

/// Fills data-i18n="key" (the text of an empty element) and
/// data-i18n-attr="name:key" with the default language.
const fill = (html) =>
  html
    .replace(/(<[^<>]*\bdata-i18n="(\w+)"[^<>]*>)(?=<\/)/g, (_, tag, key) => tag + text(key))
    .replace(/\bdata-i18n-attr="([\w-]+):(\w+)"/g, (match, name, key) => `${match} ${name}="${text(key)}"`);

const icon = '<svg class="icon" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 4v11M7 10l5 5 5-5M5 20h14"/></svg>';
const badge = (name, url) => {
  const label = (key) => `${icon}<span><small data-i18n="${key}"></small><b>${name}</b></span>`;
  return url
    ? `<a class="store store-live" href="${escape(url)}">${label("storeGet")}</a>`
    : `<span class="store">${label("storeSoon")}</span>`;
};

const shotLocales = languages
  .map(({ code }) => code)
  .filter((code) => existsSync(join(root, `assets/img/screens/${code}/01.webp`)));
if (!shotLocales.includes(base)) fail(`assets/img/screens/${base}/ is missing; run node website/tools/screens.mjs`);

const legalDocs = [
  { dir: "privacy", source: "privacy-policy" },
  { dir: "terms", source: "terms-of-use" },
];
const legalLocales = Object.fromEntries(
  legalDocs.map(({ dir, source }) => [
    dir,
    languages.map(({ code }) => code).filter((code) => existsSync(join(legalSource, source, `${code}.md`))),
  ]),
);

const jsonLd = {
  "@context": "https://schema.org",
  "@type": "MobileApplication",
  name: "Ring Toy: Water Ring Toss",
  description: en.metaDesc,
  url: `${site}/`,
  image: `${site}/assets/img/icon-512.png`,
  operatingSystem: "Android",
  applicationCategory: "GameApplication",
  inLanguage: languages.map(({ code }) => code),
  offers: { "@type": "Offer", price: "0", priceCurrency: "USD" },
  publisher: { "@type": "Organization", name: "Xocami Studio", email: "support@xocami.com" },
  ...(config.androidUrl && { installUrl: config.androidUrl }),
};

function page(template, values) {
  const parts = {
    HEAD: read("src/head.html"),
    LANGUAGE: read("src/language.html"),
    FOOTER: read("src/footer.html"),
    BADGES: badge("Google Play", config.androidUrl) + badge("App Store", config.iosUrl),
    OPTIONS: languages.map(({ code, name }) => `<option value="${code}" lang="${code}">${escape(name)}</option>`).join(""),
    LANGS: languages.map(({ code }) => code).join(" "),
    SHOT_LANGS: shotLocales.join(" "),
    SITE: site,
    THEME_COLOR: read("assets/css/tokens.css").match(/--teal-500: (#\w+)/)[1],
    ...values,
  };
  let html = read(template);
  // Twice, because a part may hold placeholders of its own.
  for (let pass = 0; pass < 2; pass++) {
    html = html.replace(/\{\{(\w+)\}\}/g, (_, name) => parts[name] ?? fail(`unknown placeholder {{${name}}}`));
  }
  return fill(html);
}

// ---- Legal texts ----

const inline = (source, code) =>
  escape(source)
    .replace(/\*\*(.+?)\*\*/g, "<strong>$1</strong>")
    .replace(/\[([^\]]+)\]\(([^)]+)\)/g, (_, label, url) => {
      const other = url.match(/^\.\.\/([\w-]+)\/([\w-]+)\.md$/);
      if (other) {
        const target = legalDocs.find(({ source: name }) => name === other[1]) ?? fail(`unknown legal link ${url}`);
        return `<a href="/${target.dir}/?language=${code}" data-keep-language>${label}</a>`;
      }
      // Without these comments Cloudflare replaces the address with a script.
      if (url.startsWith("mailto:")) return `<!--email_off--><a href="${url}">${label}</a><!--/email_off-->`;
      if (!url.startsWith("https://")) fail(`unexpected link ${url} in a legal text`);
      return `<a href="${url}">${label}</a>`;
    });

/// The Markdown that docs/legal uses: headings, paragraphs, "-" lists nested
/// by two spaces, and tables.
function markdown(source, code) {
  const out = [];
  let depth = 0;
  const closeTo = (level) => {
    for (; depth > level; depth--) out.push("</li></ul>");
  };
  const lines = source.split(/\r?\n/);
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    if (!line.trim()) continue;
    const item = line.match(/^((?: {2})*)- (.*)/);
    if (item) {
      const level = item[1].length / 2 + 1;
      if (level > depth + 1) fail(`a list skips a level: ${line}`);
      if (level > depth) {
        out.push("<ul>");
        depth = level;
      } else {
        closeTo(level);
        out.push("</li>");
      }
      out.push(`<li>${inline(item[2], code)}`);
      continue;
    }
    closeTo(0);
    const heading = line.match(/^(#{1,4}) (.*)/);
    if (heading) {
      out.push(`<h${heading[1].length}>${inline(heading[2], code)}</h${heading[1].length}>`);
    } else if (line.startsWith("|")) {
      const rows = [];
      for (; lines[i]?.startsWith("|"); i++) rows.push(lines[i].replace(/^\||\|\s*$/g, "").split("|").map((cell) => cell.trim()));
      i--;
      const row = (cells, tag) => `<tr>${cells.map((cell) => `<${tag}>${inline(cell, code)}</${tag.split(" ")[0]}>`).join("")}</tr>`;
      out.push(`<table><thead>${row(rows[0], 'th scope="col"')}</thead><tbody>${rows.slice(2).map((cells) => row(cells, "td")).join("")}</tbody></table>`);
    } else if (/^(\s|\d+[.)] |[*+>] |```|---)/.test(line)) {
      fail(`Markdown this script does not know: ${line}`);
    } else {
      out.push(`<p>${inline(line, code)}</p>`);
    }
  }
  closeTo(0);
  return out.join("\n") + "\n";
}

/// Stops the build when a word of the source is missing from the page.
function checkVerbatim(source, html, name) {
  const words = (value) => value.split(/\s+/).filter(Boolean).join(" ");
  const expected = words(
    source.replace(/^\|[-| ]+\|$/gm, "").replace(/\[([^\]]+)\]\([^)]+\)/g, "$1").replace(/^\s*- |^#+ |\*\*|\|/gm, " "),
  );
  const actual = words(
    html.replace(/<\/?strong>|<\/?a\b[^>]*>|<!--.*?-->/g, (tag) => (tag.includes("strong") ? " " : "")).replace(/<[^>]+>/g, " ")
      .replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"').replace(/&amp;/g, "&"),
  );
  if (expected !== actual) {
    const at = [...expected].findIndex((char, index) => char !== actual[index]);
    fail(`${name} differs from its source near "${expected.slice(Math.max(0, at - 40), at + 40)}"`);
  }
}

const cleanLegal = join(root, "legal");
if (existsSync(cleanLegal)) for (const file of readdirSync(cleanLegal)) if (file.endsWith(".html")) rmSync(join(cleanLegal, file));

write("index.html", page("src/index.html", {
  TITLE: "metaTitle",
  DESCRIPTION: "metaDesc",
  PATH: "",
  EXTRA_HEAD: `<script type="application/ld+json">${JSON.stringify(jsonLd).replace(/</g, "\\u003c")}</script>`,
}));

for (const { dir, source } of legalDocs) {
  if (!legalLocales[dir].includes(base)) fail(`docs/legal/${source}/${base}.md is missing`);
  const bodies = {};
  for (const code of legalLocales[dir]) {
    const lines = readFileSync(join(legalSource, source, `${code}.md`), "utf8").split(/\r?\n/);
    // Line 3 switches language in the repo; the page has its own control.
    if (!/\]\(\w+\.md\)/.test(lines[2])) fail(`line 3 of ${source}/${code}.md is not the language line`);
    lines.splice(2, 1);
    const body = lines.join("\n");
    bodies[code] = markdown(body, code);
    checkVerbatim(body, bodies[code], `${source}/${code}.md`);
    if (bodies[code].match(/<h1>/g)?.length !== 1) fail(`${source}/${code}.md needs exactly one title`);
    write(`legal/${dir}.${code}.html`, bodies[code]);
  }
  write(`${dir}/index.html`, page("src/legal.html", {
    TITLE: `${dir}Title`,
    DESCRIPTION: `${dir}Desc`,
    PATH: `${dir}/`,
    EXTRA_HEAD: "",
    DOC: dir,
    DOC_LANGS: legalLocales[dir].join(" "),
    BODY: bodies[base],
  }));
}

const unused = Object.keys(en).filter((key) => !usedKeys.has(key) && key !== "storeGet" && key !== "storeSoon");
if (unused.length) fail(`no page uses these keys: ${unused.join(", ")}`);

const paths = ["", ...legalDocs.map(({ dir }) => `${dir}/`)];
write("sitemap.xml", `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${paths.map((path) => `  <url><loc>${site}/${path}</loc></url>`).join("\n")}
</urlset>
`);
write("robots.txt", `User-agent: *\nAllow: /\nSitemap: ${site}/sitemap.xml\n`);
console.log(`built ${paths.length} pages in ${languages.length} languages`);
