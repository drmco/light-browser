use serde::{Deserialize, Serialize};
use std::collections::HashSet;

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct LayoutNode {
    pub id: String,
    pub component: String,
    pub visible: bool,
    pub width: Option<f32>,
    pub height: Option<f32>,
    #[serde(default)]
    pub children: Vec<LayoutNode>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum LayoutValidationError {
    EmptyId,
    DuplicateId(String),
    EmptyComponent(String),
    InvalidDimension(String),
}

impl LayoutNode {
    /// Validate imported layout data before a platform shell attempts to render it.
    pub fn validate(&self) -> Result<(), LayoutValidationError> {
        let mut ids = HashSet::new();
        self.validate_into(&mut ids)
    }

    fn validate_into(&self, ids: &mut HashSet<String>) -> Result<(), LayoutValidationError> {
        if self.id.trim().is_empty() {
            return Err(LayoutValidationError::EmptyId);
        }
        if !ids.insert(self.id.clone()) {
            return Err(LayoutValidationError::DuplicateId(self.id.clone()));
        }
        if self.component.trim().is_empty() {
            return Err(LayoutValidationError::EmptyComponent(self.id.clone()));
        }
        for dimension in [self.width, self.height].into_iter().flatten() {
            if !dimension.is_finite() || dimension <= 0.0 {
                return Err(LayoutValidationError::InvalidDimension(self.id.clone()));
            }
        }
        for child in &self.children {
            child.validate_into(ids)?;
        }
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn node(id: &str) -> LayoutNode {
        LayoutNode {
            id: id.into(),
            component: "panel".into(),
            visible: true,
            width: None,
            height: None,
            children: vec![],
        }
    }

    #[test]
    fn rejects_duplicate_ids() {
        let mut root = node("root");
        root.children.push(node("root"));
        assert_eq!(
            root.validate(),
            Err(LayoutValidationError::DuplicateId("root".into()))
        );
    }

    #[test]
    fn rejects_non_finite_dimensions() {
        let mut root = node("root");
        root.width = Some(f32::NAN);
        assert_eq!(
            root.validate(),
            Err(LayoutValidationError::InvalidDimension("root".into()))
        );
    }
}
