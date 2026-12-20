use serde::{Deserialize, Serialize};

/// Metadata for an imported browser add-on. This is not an execution runtime.
/// Chromium/Firefox extension code must never be run until a permissioned,
/// sandboxed compatibility layer has been implemented and audited.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct ExtensionRecord {
    pub id: String,
    pub name: String,
    pub version: String,
    pub source: ExtensionSource,
    pub requested_permissions: Vec<String>,
    pub enabled: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum ExtensionSource {
    Chromium,
    Firefox,
    ImportedPackage,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ExtensionValidationError {
    EmptyId,
    EmptyName,
    EmptyVersion,
    TooManyPermissions,
}

impl ExtensionRecord {
    pub fn validate(&self) -> Result<(), ExtensionValidationError> {
        if self.id.trim().is_empty() {
            return Err(ExtensionValidationError::EmptyId);
        }
        if self.name.trim().is_empty() {
            return Err(ExtensionValidationError::EmptyName);
        }
        if self.version.trim().is_empty() {
            return Err(ExtensionValidationError::EmptyVersion);
        }
        if self.requested_permissions.len() > 64 {
            return Err(ExtensionValidationError::TooManyPermissions);
        }
        Ok(())
    }
}
