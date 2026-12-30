import SwiftUI
import SwiftData

struct CalendarEventItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let type: RecruitmentEventType
    let date: Date
    let isCustom: Bool
    let customEvent: RecruitmentEvent?
    let opportunity: Opportunity?
}

struct CalendarView: View {
    let profile: UserProfile
    @Environment(\.modelContext) private var modelContext

    @Query private var opportunities: [Opportunity]
    @Query(sort: \RecruitmentEvent.date, order: .forward) private var customEvents: [RecruitmentEvent]

    @State private var displayMode: CalendarDisplayMode = .month
    @State private var displayedMonth: Date = Calendar.current.startOfMonth(for: Date())
    @State private var selectedDate: Date = Calendar.current.startOfDay(for: Date())
    @State private var showAddEvent = false

    enum CalendarDisplayMode: String, CaseIterable, Identifiable {
        case month = "Month"
        case upcoming = "Upcoming"
        var id: String { rawValue }
    }

    private var allEvents: [CalendarEventItem] {
        var items: [CalendarEventItem] = []

        for opp in opportunities {
            if let open = opp.applicationStartDate {
                items.append(CalendarEventItem(
                    id: "open_\(opp.id)",
                    title: "\(opp.title) Opens",
                    subtitle: opp.organisation,
                    type: .applicationOpening,
                    date: open,
                    isCustom: false,
                    customEvent: nil,
                    opportunity: opp
                ))
            }
            if let close = opp.applicationEndDate {
                items.append(CalendarEventItem(
                    id: "close_\(opp.id)",
                    title: "\(opp.title) Deadline",
                    subtitle: opp.organisation,
                    type: .applicationDeadline,
                    date: close,
                    isCustom: false,
                    customEvent: nil,
                    opportunity: opp
                ))
            }
            if let exam = opp.examinationDate {
                items.append(CalendarEventItem(
                    id: "exam_\(opp.id)",
                    title: "\(opp.title) Exam",
                    subtitle: opp.organisation,
                    type: .examination,
                    date: exam,
                    isCustom: false,
                    customEvent: nil,
                    opportunity: opp
                ))
            }
        }

        for event in customEvents {
            items.append(CalendarEventItem(
                id: "custom_\(event.id)",
                title: event.title,
                subtitle: event.location.isEmpty ? (event.linkedOpportunityTitle ?? "Custom event") : event.location,
                type: event.eventType,
                date: event.date,
                isCustom: true,
                customEvent: event,
                opportunity: nil
            ))
        }

        return items.sorted { $0.date < $1.date }
    }

    private var upcomingEvents: [CalendarEventItem] {
        let start = Calendar.current.startOfDay(for: Date())
        return allEvents.filter { $0.date >= start }
    }

    private var eventsForSelectedDay: [CalendarEventItem] {
        allEvents.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.md) {
                    Picker("View", selection: $displayMode) {
                        ForEach(CalendarDisplayMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    if displayMode == .month {
                        monthCalendarCard
                        selectedDaySection
                    } else {
                        upcomingListSection
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(AppPalette.groupedBackground)
            .navigationTitle("Calendar")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddEvent = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add calendar event")
                }
            }
            .sheet(isPresented: $showAddEvent) {
                AddEventSheet(defaultDate: selectedDate)
            }
        }
    }

    private var monthCalendarCard: some View {
        let cal = Calendar.current
        let days = cal.daysInMonthGrid(for: displayedMonth)
        let weekdays = cal.shortWeekdaySymbols

        return VStack(spacing: 12) {
            HStack {
                Button {
                    withAnimation(AppAnimation.snappy) {
                        displayedMonth = cal.date(byAdding: .month, value: -1, to: displayedMonth) ?? displayedMonth
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 34, height: 34)
                        .background(AppPalette.elevatedSurface, in: Circle())
                }

                Spacer()

                Text(DateFormatting.monthYearHeader.string(from: displayedMonth))
                    .font(.headline)

                Spacer()

                Button {
                    withAnimation(AppAnimation.snappy) {
                        displayedMonth = cal.date(byAdding: .month, value: 1, to: displayedMonth) ?? displayedMonth
                    }
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 34, height: 34)
                        .background(AppPalette.elevatedSurface, in: Circle())
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
                ForEach(weekdays, id: \.self) { symbol in
                    Text(symbol.prefix(2))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }

                ForEach(Array(days.enumerated()), id: \.offset) { _, date in
                    if let date {
                        let isSelected = cal.isDate(date, inSameDayAs: selectedDate)
                        let isToday = cal.isDateInToday(date)
                        let dayEvents = allEvents.filter { cal.isDate($0.date, inSameDayAs: date) }

                        Button {
                            withAnimation(AppAnimation.snappy) {
                                selectedDate = date
                            }
                        } label: {
                            VStack(spacing: 3) {
                                Text("\(cal.component(.day, from: date))")
                                    .font(.subheadline.weight(isSelected || isToday ? .bold : .regular))
                                    .foregroundStyle(isSelected ? .white : (isToday ? AppPalette.primary : .primary))
                                HStack(spacing: 2) {
                                    ForEach(dayEvents.prefix(3)) { ev in
                                        Circle()
                                            .fill(isSelected ? Color.white : ev.type.color)
                                            .frame(width: 4, height: 4)
                                    }
                                }
                                .frame(height: 5)
                            }
                            .frame(height: 40)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(isSelected ? AppPalette.primary : (isToday ? AppPalette.primary.opacity(0.12) : .clear))
                            )
                        }
                        .buttonStyle(.plain)
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }
        }
        .surfaceCard()
    }

    private var selectedDaySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeaderRow(title: DateFormatting.shortDate.string(from: selectedDate))

            if eventsForSelectedDay.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "calendar")
                        .foregroundStyle(.secondary)
                    Text("No events scheduled for this day.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .surfaceCard()
            } else {
                ForEach(eventsForSelectedDay) { item in
                    eventCard(item)
                }
            }
        }
    }

    private var upcomingListSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if upcomingEvents.isEmpty {
                ExamAlertEmptyState(
                    systemImage: "calendar.badge.plus",
                    title: "No Upcoming Dates Yet",
                    message: "Add custom exams, interviews, or document verification dates, or save notifications with closing dates.",
                    primaryActionTitle: "Add Custom Event",
                    primaryAction: { showAddEvent = true }
                )
                .surfaceCard(padding: 8)
            } else {
                ForEach(upcomingEvents) { item in
                    eventCard(item)
                }
            }
        }
    }

    @ViewBuilder
    private func eventCard(_ item: CalendarEventItem) -> some View {
        if let opp = item.opportunity {
            NavigationLink {
                OpportunityDetailView(opportunity: opp, profile: profile)
            } label: {
                eventCardBody(item)
            }
            .buttonStyle(PressableScaleButtonStyle())
        } else {
            eventCardBody(item)
                .contextMenu {
                    if let custom = item.customEvent {
                        Button(role: .destructive) {
                            if let id = custom.reminderIdentifier {
                                NotificationManager.shared.removeEventReminder(identifier: id)
                            }
                            modelContext.delete(custom)
                            try? modelContext.save()
                        } label: {
                            Label("Delete Event", systemImage: "trash")
                        }
                    }
                }
        }
    }

    private func eventCardBody(_ item: CalendarEventItem) -> some View {
        HStack(spacing: 12) {
            RoundedIconBadge(systemImage: item.type.systemImage, tint: item.type.color, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text("\(item.type.rawValue) • \(item.subtitle)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(DateFormatting.compactDayMonth.string(from: item.date))
                .font(.caption.weight(.bold))
                .foregroundStyle(item.type.color)
        }
        .surfaceCard(padding: 12, cornerRadius: 14)
    }
}

private extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        let components = dateComponents([.year, .month], from: date)
        return self.date(from: components) ?? date
    }

    func daysInMonthGrid(for monthStart: Date) -> [Date?] {
        guard let range = range(of: .day, in: .month, for: monthStart) else { return [] }
        let firstWeekday = component(.weekday, from: monthStart)
        let leadingEmpty = (firstWeekday - firstWeekdayOffset + 7) % 7
        var cells: [Date?] = Array(repeating: nil, count: leadingEmpty)
        for day in range {
            if let date = self.date(byAdding: .day, value: day - 1, to: monthStart) {
                cells.append(date)
            }
        }
        return cells
    }

    private var firstWeekdayOffset: Int { firstWeekday }
}
