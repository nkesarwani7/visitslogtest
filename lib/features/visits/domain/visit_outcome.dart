enum VisitOutcome {
  interested('Interested'),
  followUp('Follow-up needed'),
  notInterested('Not interested');

  const VisitOutcome(this.label);
  final String label;
}
