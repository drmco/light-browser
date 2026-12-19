use serde::{Deserialize, Serialize};

/// Search provider selection. Custom providers are represented by a validated URL template.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "kind", content = "value", rename_all = "snake_case")]
pub enum SearchEngine {
    Light,
    Google,
    Bing,
    Brave,
    Yahoo,
    Custom(String),
}

impl Default for SearchEngine {
    fn default() -> Self {
        Self::Light
    }
}

/// Settings are deliberately local-first; account sync is an optional separate service.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(default)]
pub struct BrowserSettings {
    pub search_engine: SearchEngine,
    pub block_trackers: bool,
    pub block_third_party_cookies: bool,
    pub https_only: bool,
    pub telemetry_enabled: bool,
    pub restore_last_session: bool,
    pub desktop_mode: bool,
}

impl Default for BrowserSettings {
    fn default() -> Self {
        Self {
            search_engine: SearchEngine::default(),
            block_trackers: true,
            block_third_party_cookies: true,
            https_only: false,
            telemetry_enabled: false,
            restore_last_session: true,
            desktop_mode: false,
        }
    }
}
