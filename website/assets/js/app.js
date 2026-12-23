// Runs in <head>, so that a page in another language is never first shown in English.
(function () {
  const html = document.documentElement;
  const list = (value) => (value || "").split(" ").filter(Boolean);
  const languages = list(html.dataset.langs);
  const params = new URLSearchParams(location.search);

  function supported(raw) {
    const wanted = (raw || "").toLowerCase().replace(/_/g, "-");
    const match = (code) => languages.find((known) => known.toLowerCase() === code);
    return match(wanted) || match(wanted.split("-")[0]);
  }

  let language = supported(params.get("language") || params.get("lang") || params.get("locale"));
  const ready = new Promise((resolve) => document.addEventListener("DOMContentLoaded", resolve));
  const get = (path) =>
    fetch(path).then((response) => {
      if (!response.ok) throw new Error(path);
      return response;
    });
  const inLanguage = (codes, code) => (codes.includes(code) ? code : languages[0]);

  function keepLanguage() {
    if (!language) return;
    for (const link of document.querySelectorAll("a[data-keep-language]")) {
      const url = new URL(link.href);
      url.searchParams.set("language", language);
      link.href = url.pathname + url.search;
    }
  }

  function showShots(code) {
    for (const image of document.querySelectorAll("img[data-shot]")) {
      const path = `/assets/img/screens/${inLanguage(list(html.dataset.shotLangs), code)}/${image.dataset.shot}`;
      if (image.getAttribute("src") === `${path}.webp`) continue;
      image.srcset = `${path}.webp 360w, ${path}@2x.webp 720w`;
      image.src = `${path}.webp`;
    }
  }

  async function show(code) {
    const docLanguage = html.dataset.doc && inLanguage(list(html.dataset.docLangs), code);
    const [texts, doc] = await Promise.all([
      get(`/content/${code}.json`).then((response) => response.json()),
      docLanguage && get(`/legal/${html.dataset.doc}.${docLanguage}.html`).then((response) => response.text()),
    ]);
    await ready;
    if (code !== (language || languages[0])) return;
    html.lang = code;
    for (const element of document.querySelectorAll("[data-i18n]")) element.textContent = texts[element.dataset.i18n];
    for (const element of document.querySelectorAll("[data-i18n-attr]")) {
      const [name, key] = element.dataset.i18nAttr.split(":");
      element.setAttribute(name, texts[key]);
    }
    if (doc) {
      const article = document.getElementById("doc");
      article.innerHTML = doc;
      article.lang = docLanguage;
    }
    showShots(code);
    keepLanguage();
  }

  if (language && language !== languages[0]) {
    html.classList.add("translating");
    show(language)
      .catch(() => {
        language = undefined;
        document.getElementById("language").value = languages[0];
      })
      .finally(() => html.classList.remove("translating"));
  }

  ready.then(() => {
    keepLanguage();
    const select = document.getElementById("language");
    select.value = language || languages[0];
    select.addEventListener("change", () => {
      language = select.value;
      history.replaceState(null, "", `?language=${language}${location.hash}`);
      show(language).catch(() => location.reload());
    });

    const menu = document.getElementById("menu");
    if (!menu) return;
    const nav = document.getElementById("nav");
    const open = (value) => {
      menu.setAttribute("aria-expanded", value);
      nav.classList.toggle("open", value);
    };
    menu.addEventListener("click", () => open(menu.getAttribute("aria-expanded") !== "true"));
    nav.addEventListener("click", (event) => event.target.closest("a") && open(false));
    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape" && nav.classList.contains("open")) {
        open(false);
        menu.focus();
      }
    });
  });
})();
