public enum ExerciseLibraryError: Error, Equatable {
  case missingFile
  case unsupportedSchema(Int)
}
