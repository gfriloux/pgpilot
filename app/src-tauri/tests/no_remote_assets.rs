//! The UI must not load anything from a third-party origin: fonts are bundled
//! in `app/public/fonts/` (issue #55). These checks read the frontend entry
//! point, the Tauri CSP and the stylesheet; they start no webview.

use std::fs;
use std::path::{Path, PathBuf};

fn app_dir() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .parent()
    .expect("src-tauri has a parent directory")
    .to_path_buf()
}

fn read(relative: &str) -> String {
  let path = app_dir().join(relative);
  fs::read_to_string(&path).unwrap_or_else(|e| panic!("cannot read {}: {e}", path.display()))
}

fn csp() -> String {
  let conf: serde_json::Value =
    serde_json::from_str(&read("src-tauri/tauri.conf.json")).expect("tauri.conf.json is JSON");
  conf["app"]["security"]["csp"]
    .as_str()
    .expect("app.security.csp is a string")
    .to_string()
}

/// Values of every `url(...)` found in a stylesheet, quotes removed.
fn css_urls(css: &str) -> Vec<String> {
  css
    .split("url(")
    .skip(1)
    .filter_map(|rest| rest.split(')').next())
    .map(|raw| raw.trim().trim_matches(['\'', '"']).to_string())
    .collect()
}

#[test]
fn index_html_references_no_remote_origin() {
  let html = read("index.html");
  for scheme in ["http://", "https://", "href=\"//", "src=\"//"] {
    assert!(
      !html.contains(scheme),
      "app/index.html references a remote origin ({scheme}): bundle the asset instead"
    );
  }
}

#[test]
fn csp_allows_only_tauri_local_origins() {
  let csp = csp();
  let remote: Vec<&str> = csp
    .split([' ', ';'])
    .filter(|source| source.starts_with("http://") || source.starts_with("https://"))
    .filter(|source| !matches!(*source, "http://ipc.localhost" | "https://asset.localhost"))
    .collect();
  assert!(
    remote.is_empty(),
    "the CSP allows remote origins: {remote:?}"
  );
}

#[test]
fn csp_lets_the_bundled_fonts_load() {
  let csp = csp();
  let font_src = csp
    .split(';')
    .map(str::trim)
    .find(|directive| directive.starts_with("font-src "))
    .expect("the CSP has a font-src directive");
  assert_eq!(font_src, "font-src 'self'");
}

#[test]
fn stylesheet_fonts_are_bundled_files() {
  let css = read("src/styles/theme.css");
  let urls = css_urls(&css);
  let fonts: Vec<&String> = urls.iter().filter(|url| url.ends_with(".woff2")).collect();
  assert!(!fonts.is_empty(), "theme.css declares no bundled font");
  for url in &urls {
    assert!(
      url.starts_with('/') && !url.starts_with("//"),
      "theme.css loads {url} from outside the bundle"
    );
    let file = app_dir().join("public").join(url.trim_start_matches('/'));
    assert!(file.is_file(), "{url} has no file at {}", file.display());
  }
  for family in ["Inter", "JetBrains Mono", "Bebas Neue", "Russo One"] {
    assert!(
      css.contains(&format!("font-family: '{family}';")),
      "theme.css has no @font-face for {family}"
    );
  }
}
