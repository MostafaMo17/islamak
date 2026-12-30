enum HomeShortcut { morningAdhkar, eveningAdhkar, adhkar, kahfReminder, tasbih }

/// What fits this time of day, most relevant first.
List<HomeShortcut> homeShortcutsAt(DateTime now) => [
  if (now.weekday == DateTime.friday) HomeShortcut.kahfReminder,
  switch (now.hour) {
    >= 4 && < 12 => HomeShortcut.morningAdhkar,
    >= 15 => HomeShortcut.eveningAdhkar,
    _ => HomeShortcut.adhkar,
  },
  HomeShortcut.tasbih,
];
