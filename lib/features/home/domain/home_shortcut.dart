enum HomeShortcut {
  morningAdhkar,
  eveningAdhkar,
  adhkar,
  tasbih,
  qibla,
  khatmah,
}

/// What fits this time of day, most relevant first.
List<HomeShortcut> homeShortcutsAt(DateTime now) => [
  switch (now.hour) {
    >= 4 && < 12 => HomeShortcut.morningAdhkar,
    >= 15 => HomeShortcut.eveningAdhkar,
    _ => HomeShortcut.adhkar,
  },
  HomeShortcut.tasbih,
  HomeShortcut.qibla,
  HomeShortcut.khatmah,
];
