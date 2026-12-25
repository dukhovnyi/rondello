import DesignSystem
import GymClient
import Models
import SwiftUI
import SwiftUINavigation

/// Figma `19f Edit gym`. `19g Update this week` comes with plan generation.
public struct EditGymView: View {
  @Bindable var model: EditGymModel

  public init(model: EditGymModel) {
    self.model = model
  }

  public var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
        DSTextField(
          "Gym name",
          text: $model.name,
          helper: "Shown only to you",
          error: model.isNameMissing ? "Enter a name" : nil
        )
        .textInputAutocapitalization(.words)
        .submitLabel(.done)
        HStack(alignment: .firstTextBaseline, spacing: CGFloat.ds.spacing.s) {
          DSSectionLabel("Equipment")
          Spacer(minLength: 0)
          Text("^[\(model.selectedCount) item](inflect: true)")
            .dsTextStyle(.bodyS)
            .foregroundStyle(Color.ds.text.tertiary)
        }
        .padding(.top, CGFloat.ds.spacing.s)
        EquipmentPicker(model: model, showsCounts: true)
        DSSectionLabel("Gym")
          .padding(.top, CGFloat.ds.spacing.l)
        DSCard(padding: 0, cornerRadius: CGFloat.ds.radius.panel) {
          DSListRow(destructive: "Delete gym", showsDivider: false) { model.deleteButtonTapped() }
        }
      }
      .padding(.horizontal, CGFloat.ds.spacing.margin)
      .padding(.top, CGFloat.ds.spacing.s)
      .padding(.bottom, CGFloat.ds.spacing.xl)
    }
    .scrollDismissesKeyboard(.interactively)
    .safeAreaInset(edge: .bottom, spacing: 0) { footer }
    .background(Color.ds.bg.canvas)
    .navigationTitle("Edit gym")
    .navigationBarTitleDisplayMode(.inline)
    // Going back must not drop changes without asking, so it goes through the model.
    .navigationBarBackButtonHidden()
    .toolbar {
      ToolbarItem(placement: .topBarLeading) {
        Button("Back", systemImage: "chevron.left") { model.cancelButtonTapped() }
          .labelStyle(.iconOnly)
      }
      ToolbarItem(placement: .topBarTrailing) {
        Button("Cancel") { model.cancelButtonTapped() }
          .tint(Color.ds.nav.action)
      }
    }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }

  private var footer: some View {
    VStack(spacing: 6) {
      Text(summary)
        .dsTextStyle(.bodyS)
        .foregroundStyle(Color.ds.text.secondary)
      DSButton("Save changes", trailingSystemImage: nil) { Task { await model.saveButtonTapped() } }
        .disabled(!model.canSave)
    }
    .padding(.horizontal, CGFloat.ds.spacing.margin)
    .padding(.top, CGFloat.ds.spacing.m)
    .padding(.bottom, CGFloat.ds.spacing.l)
    .frame(maxWidth: .infinity)
    .background(Color.ds.bg.canvas)
    .overlay(alignment: .top) {
      Rectangle().fill(Color.ds.border.default).frame(height: CGFloat.ds.border.hairline)
    }
  }

  private var summary: LocalizedStringKey {
    let items = model.selectedCount
    guard model.changeCount > 0 else { return "No changes · ^[\(items) item](inflect: true)" }
    return "^[\(model.changeCount) change](inflect: true) · ^[\(items) item](inflect: true)"
  }
}

#Preview {
  NavigationStack {
    EditGymView(model: EditGymModel(gym: .preview, isActive: true))
  }
}
