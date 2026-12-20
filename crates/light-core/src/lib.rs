//! Shared, platform-independent data models for LIGHT.
//! Platform shells and the browser engine must not bypass these validated models.

pub mod extensions;
pub mod layout;
pub mod settings;
pub mod theme;

pub use extensions::{ExtensionRecord, ExtensionSource};
pub use layout::{LayoutNode, LayoutValidationError};
pub use settings::{BrowserSettings, SearchEngine};
pub use theme::{ThemeTokens, UiDensity};

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn default_settings_are_private_by_default() {
        let settings = BrowserSettings::default();
        assert!(settings.block_trackers);
        assert!(!settings.telemetry_enabled);
    }
}
