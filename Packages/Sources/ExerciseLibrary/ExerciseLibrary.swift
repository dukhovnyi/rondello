import Foundation
import Models

/// Loads the training content bundled with the app.
public enum ExerciseLibrary {
  package static var contentURL: URL? {
    Bundle.module.url(forResource: "training-content", withExtension: "json")
  }

  public static func bundled() throws -> TrainingContent {
    guard let url = contentURL else {
      throw ExerciseLibraryError.missingFile
    }
    return try decode(Data(contentsOf: url))
  }

  public static func decode(_ data: Data) throws -> TrainingContent {
    let content = try JSONDecoder().decode(TrainingContent.self, from: data)
    guard content.schemaVersion == TrainingContent.supportedSchemaVersion else {
      throw ExerciseLibraryError.unsupportedSchema(content.schemaVersion)
    }
    return content
  }
}
