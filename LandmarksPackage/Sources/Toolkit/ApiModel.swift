/// Marker protocol for API response models.
/// All API models are decoded from JSON and never constructed manually.
public protocol ApiModel: Codable, Hashable, Sendable {}
