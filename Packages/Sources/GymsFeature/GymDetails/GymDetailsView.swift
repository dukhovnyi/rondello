import DesignSystem
import EquipmentUI
import GymClient
import Models
import SwiftUI
import SwiftUINavigation

/// Figma `19-1 Gym sheet · Other gym` and `19-2 Gym sheet · Active gym`.
/// The sheet is as tall as its content; a long equipment list scrolls above the buttons.
struct GymDetailsView: View {
  @Bindable var model: GymDetailsModel
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @State private var contentHeight: CGFloat = 400
  @State private var footerHeight: CGFloat = 150

  var body: some View {
    ScrollView {
      content
        .padding(.horizontal, CGFloat.ds.spacing.margin)
        .padding(.top, 28)
        .padding(.bottom, CGFloat.ds.spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
    }
    .scrollBounceBehavior(.basedOnSize)
    .safeAreaInset(edge: .bottom, spacing: 0) {
      footer
        .padding(.horizontal, CGFloat.ds.spacing.margin)
        .padding(.bottom, CGFloat.ds.spacing.l)
        .frame(maxWidth: .infinity)
        .background(Color.ds.bg.canvas)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { footerHeight = $0 }
    }
    .background(Color.ds.bg.canvas)
    .presentationDetents([.height(contentHeight + footerHeight)])
    .presentationDragIndicator(.visible)
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }

  private var content: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.l) {
      VStack(alignment: .leading, spacing: 10) {
        Text(eyebrow)
          .dsLabelStyle()
          .foregroundStyle(Color.ds.text.secondary)
        Text(verbatim: model.gym.name)
          .dsTextStyle(.display3)
          .foregroundStyle(Color.ds.text.primary)
          .accessibilityAddTraits(.isHeader)
      }
      .padding(.bottom, CGFloat.ds.spacing.m)
      DSSectionLabel("Equipment")
      if model.gym.equipment.isEmpty {
        Text("Nothing ticked yet. Edit the gym to add its equipment.")
          .dsTextStyle(.bodyM)
          .foregroundStyle(Color.ds.text.secondary)
      } else {
        equipment
      }
      if !model.isActive {
        Text("Makes this your gym: your plan is built for its equipment. Just for today? Change the gym on Today.")
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.secondary)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
  }

  private var eyebrow: LocalizedStringKey {
    model.isActive ? "Active · ^[\(model.gym.equipment.count) item](inflect: true)" : model.gym.summary
  }

  private var equipment: some View {
    let columns = Array(
      repeating: GridItem(.flexible(), spacing: CGFloat.ds.spacing.s, alignment: .top),
      count: dynamicTypeSize.isAccessibilitySize ? 2 : 3
    )
    return LazyVGrid(columns: columns, spacing: CGFloat.ds.spacing.m) {
      ForEach(model.gym.orderedEquipment, id: \.self) { item in
        DSGlyphItem(item.title, glyph: item.glyph)
      }
    }
  }

  private var footer: some View {
    VStack(spacing: 10) {
      if !model.isActive {
        DSButton("Train here from now on") { Task { await model.trainHereButtonTapped() } }
      }
      DSButton("Edit gym", variant: .outline, trailingSystemImage: nil) { model.editButtonTapped() }
        .frame(maxWidth: .infinity)
    }
    .disabled(model.isSaving)
  }
}

#Preview {
  GymDetailsView(model: GymDetailsModel(gym: .preview, isActive: false))
}
