use serde::{Deserialize, Serialize};

/// Versioned visual design tokens shared by every LIGHT platform shell.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(default)]
pub struct ThemeTokens {
    pub schema_version: u32,
    pub accent: String,
    pub background: String,
    pub surface: String,
    pub text: String,
    pub wallpaper_uri: Option<String>,
    pub font_family: String,
    pub corner_radius: u8,
    pub glass_enabled: bool,
    pub animations_enabled: bool,
    pub density: UiDensity,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum UiDensity {
    Compact,
    Comfortable,
    Spacious,
}

impl Default for UiDensity {
    fn default() -> Self {
        Self::Comfortable
    }
}

impl Default for ThemeTokens {
    fn default() -> Self {
        Self {
            schema_version: 1,
            accent: "#A9BDD1".into(),
            background: "#090D12".into(),
            surface: "#111A24".into(),
            text: "#F4F7FA".into(),
            wallpaper_uri: None,
            font_family: "System".into(),
            corner_radius: 18,
            glass_enabled: true,
            animations_enabled: true,
            density: UiDensity::Comfortable,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ThemeValidationError {
    UnsupportedVersion,
    InvalidColor(&'static str),
    InvalidFontFamily,
}

impl ThemeTokens {
    pub fn validate(&self) -> Result<(), ThemeValidationError> {
        if self.schema_version != 1 {
            return Err(ThemeValidationError::UnsupportedVersion);
        }
        for (name, value) in [
            ("accent", &self.accent),
            ("background", &self.background),
            ("surface", &self.surface),
            ("text", &self.text),
        ] {
            let valid = value.len() == 7
                && value.starts_with('#')
                && value[1..].bytes().all(|b| b.is_ascii_hexdigit());
            if !valid {
                return Err(match name {
                    "accent" => ThemeValidationError::InvalidColor("accent"),
                    "background" => ThemeValidationError::InvalidColor("background"),
                    "surface" => ThemeValidationError::InvalidColor("surface"),
                    _ => ThemeValidationError::InvalidColor("text"),
                });
            }
        }
        if self.font_family.trim().is_empty() {
            return Err(ThemeValidationError::InvalidFontFamily);
        }
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn default_theme_is_valid() {
        assert!(ThemeTokens::default().validate().is_ok());
    }

    #[test]
    fn rejects_invalid_color() {
        let mut t = ThemeTokens::default();
        t.accent = "blue".into();
        assert_eq!(
            t.validate(),
            Err(ThemeValidationError::InvalidColor("accent"))
        );
    }
}
