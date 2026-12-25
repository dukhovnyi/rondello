import DesignSystem
import EquipmentUI
import GymClient
import Models
import SwiftUI
import SwiftUINavigation

/// Figma `19d New gym · Saved`. "Use it this week" becomes "Train here from now on"
/// until there is a week plan to rebuild.
public struct GymSavedView: View {
  @Bindable var model: GymSavedModel

  public init(model: GymSavedModel) {
    self.model = model
  }

  public var body: some View {
    ScrollView {
      VStack(spacing: CGFloat.ds.spacing.step) {
        Circle()
          .strokeBorder(Color.ds.brand.primary, lineWidth: 38)
          .frame(width: 200, height: 200)
          .padding(.bottom, CGFloat.ds.spacing.l)
          .accessibilityHidden(true)
        Text("\(model.gym.name) is saved.")
          .dsTextStyle(.display1)
          .foregroundStyle(Color.ds.text.primary)
          .multilineTextAlignment(.center)
          .accessibilityAddTraits(.isHeader)
        Text(model.gym.summary)
          .dsTextStyle(.bodyM)
          .foregroundStyle(Color.ds.text.secondary)
        glyphs
        card
      }
      .padding(.horizontal, CGFloat.ds.spacing.margin)
      .padding(.vertical, CGFloat.ds.spacing.xxl)
      .frame(maxWidth: .infinity)
    }
    .scrollBounceBehavior(.basedOnSize)
    .safeAreaInset(edge: .bottom) { footer }
    .background(Color.ds.bg.canvas)
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }

  /// A taste of the list; the count above says how many there are.
  private var glyphs: some View {
    HStack(spacing: CGFloat.ds.spacing.l) {
      ForEach(model.gym.orderedEquipment.prefix(6), id: \.self) { item in
        item.glyph
          .renderingMode(.template)
          .resizable()
          .scaledToFit()
          .frame(width: 28, height: 28)
          .foregroundStyle(Color.ds.icon.default)
      }
    }
    .accessibilityHidden(true)
  }

  private var card: some View {
    DSCard {
      VStack(alignment: .leading, spacing: 6) {
        Text(model.isActive ? "This is your gym now" : "Training there from now on?")
          .dsTextStyle(.bodyLSemibold)
          .foregroundStyle(Color.ds.text.primary)
        Text(
          model.isActive
            ? "Your plan is built for the equipment here."
            : "Your plan will be built for \(model.gym.name). You can change it anytime in Gyms."
        )
        .dsTextStyle(.bodyS)
        .foregroundStyle(Color.ds.text.secondary)
      }
    }
  }

  private var footer: some View {
    VStack(spacing: CGFloat.ds.spacing.s) {
      if model.isActive {
        DSButton("Done") { model.doneButtonTapped() }
      } else {
        DSButton("Train here from now on") { Task { await model.trainHereButtonTapped() } }
        DSButton("Later", variant: .outline, trailingSystemImage: nil) { model.doneButtonTapped() }
      }
    }
    .disabled(model.isSaving)
    .padding(.horizontal, CGFloat.ds.spacing.margin)
    .padding(.vertical, CGFloat.ds.spacing.l)
    .background(Color.ds.bg.canvas)
  }
}

#Preview {
  GymSavedView(model: GymSavedModel(gym: .preview, isActive: false))
}
