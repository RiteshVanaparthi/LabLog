class Experiment {
  const Experiment({
    this.id,
    required this.title,
    required this.subject,
    required this.objective,
    this.hypothesis,
    this.procedure,
    this.conclusion,
    this.status = 'ongoing',
    this.createdAt,
    this.updatedAt,
    this.tags = const [],
  });
  final int? id;
  final String title, subject, objective, status;
  final String? hypothesis, procedure, conclusion, createdAt, updatedAt;
  final List<String> tags;
  Map<String, Object?> toMap() => {
    'title': title,
    'subject': subject,
    'objective': objective,
    'hypothesis': hypothesis,
    'procedure': procedure,
    'conclusion': conclusion,
    'status': status,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'tags': tags.join(','),
  };
  factory Experiment.fromMap(Map<String, Object?> map) => Experiment(
    id: map['id'] as int,
    title: map['title'] as String,
    subject: map['subject'] as String,
    objective: map['objective'] as String,
    hypothesis: map['hypothesis'] as String?,
    procedure: map['procedure'] as String?,
    conclusion: map['conclusion'] as String?,
    status: map['status'] as String,
    createdAt: map['created_at'] as String,
    updatedAt: map['updated_at'] as String,
    tags:
        (map['tags'] as String?)
            ?.split(',')
            .where((t) => t.isNotEmpty)
            .toList() ??
        const [],
  );
}
