import 'package:flutter/material.dart';

void main() {
  runApp(const RadioComunitariaApp());
}

class RadioComunitariaApp extends StatelessWidget {
  const RadioComunitariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF176B63);
    return MaterialApp(
      title: 'Rádio Comunitária',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brand,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F7F6),
          foregroundColor: Color(0xFF173B37),
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDCE5E2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDCE5E2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: brand, width: 1.6),
          ),
        ),
      ),
      home: const ProgramListPage(),
    );
  }
}

class RadioProgram {
  const RadioProgram({
    required this.name,
    required this.host,
    required this.time,
  });

  final String name;
  final String host;
  final String time;
}

class ProgramListPage extends StatefulWidget {
  const ProgramListPage({super.key});

  @override
  State<ProgramListPage> createState() => _ProgramListPageState();
}

class _ProgramListPageState extends State<ProgramListPage> {
  final List<RadioProgram> _programs = [
    const RadioProgram(name: 'Notícias', host: 'João', time: '8h'),
  ];

  Future<void> _openForm({int? index}) async {
    final existing = index == null ? null : _programs[index];
    final result = await Navigator.of(context).push<RadioProgram>(
      MaterialPageRoute(
        builder: (_) => ProgramFormPage(program: existing),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      if (index == null) {
        _programs.add(result);
      } else {
        _programs[index] = result;
      }
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(index == null
              ? 'Programa cadastrado com sucesso.'
              : 'Programa atualizado com sucesso.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _removeProgram(int index) async {
    final program = _programs[index];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir programa?'),
        content: Text('O programa “${program.name}” será removido da lista.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _programs.removeAt(index));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Programa removido.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.radio_rounded, size: 27),
            SizedBox(width: 10),
            Text('Rádio Comunitária'),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            _WelcomeCard(programCount: _programs.length),
            const SizedBox(height: 26),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final heading = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Programação',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF173B37),
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _programs.isEmpty
                                  ? 'Seus programas aparecerão aqui.'
                                  : '${_programs.length} ${_programs.length == 1 ? 'programa cadastrado' : 'programas cadastrados'}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.black54),
                            ),
                          ],
                        );
                        final addButton = FilledButton.icon(
                          onPressed: () => _openForm(),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Novo programa'),
                        );

                        if (constraints.maxWidth < 520) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              heading,
                              const SizedBox(height: 12),
                              addButton,
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(child: heading),
                            addButton,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    if (_programs.isEmpty)
                      const _EmptyState()
                    else
                      ...List.generate(
                        _programs.length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ProgramCard(
                            program: _programs[index],
                            onEdit: () => _openForm(index: index),
                            onDelete: () => _removeProgram(index),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.programCount});

  final int programCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF176B63), Color(0xFF24877A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'A voz da\ncomunidade.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  programCount == 0
                      ? 'Organize os programas da sua rádio.'
                      : 'Organize a programação da sua rádio.',
                  style: const TextStyle(
                    color: Color(0xFFD7F0EA),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.graphic_eq_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({
    required this.program,
    required this.onEdit,
    required this.onDelete,
  });

  final RadioProgram program;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE7ECEA)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 15, 8, 15),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE6F2EF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.mic_none_rounded,
                color: Color(0xFF176B63),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    program.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF173B37),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      _ProgramDetail(
                        icon: Icons.person_outline_rounded,
                        text: program.host,
                      ),
                      _ProgramDetail(
                        icon: Icons.schedule_rounded,
                        text: program.time,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ProgramAction(
                  icon: Icons.edit_outlined,
                  label: 'Editar',
                  onTap: onEdit,
                ),
                _ProgramAction(
                  icon: Icons.delete_outline_rounded,
                  label: 'Excluir',
                  onTap: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgramAction extends StatelessWidget {
  const _ProgramAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 76,
        height: 30,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: const Color(0xFF536B66)),
            const SizedBox(width: 5),
            Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF536B66))),
          ],
        ),
      ),
    );
  }
}

class _ProgramDetail extends StatelessWidget {
  const _ProgramDetail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.black45),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7ECEA)),
      ),
      child: const Column(
        children: [
          Icon(Icons.library_music_outlined, size: 40, color: Color(0xFF71918B)),
          SizedBox(height: 12),
          Text(
            'Nenhum programa por enquanto',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          SizedBox(height: 6),
          Text(
            'Toque em “Novo programa” para adicionar o primeiro.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class ProgramFormPage extends StatefulWidget {
  const ProgramFormPage({super.key, this.program});

  final RadioProgram? program;

  @override
  State<ProgramFormPage> createState() => _ProgramFormPageState();
}

class _ProgramFormPageState extends State<ProgramFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _hostController;
  late final TextEditingController _timeController;
  late TimeOfDay _selectedTime;

  bool get _isEditing => widget.program != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.program?.name ?? '');
    _hostController = TextEditingController(text: widget.program?.host ?? '');
    _selectedTime = _parseTime(widget.program?.time) ??
        const TimeOfDay(hour: 8, minute: 0);
    _timeController = TextEditingController(text: _formatTime(_selectedTime));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hostController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  TimeOfDay? _parseTime(String? value) {
    final match = RegExp(r'^(\d{1,2})(?::(\d{2}))?\s*h?
    if (value == null || value.trim().isEmpty) {
      return 'Preencha este campo.';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      RadioProgram(
        name: _nameController.text.trim(),
        host: _hostController.text.trim(),
        time: _formatTime(_selectedTime),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar programa' : 'Novo programa'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              Text(
                _isEditing
                    ? 'Atualize as informações da programação.'
                    : 'Preencha os dados para incluir um programa na rádio.',
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 24),
              _FormField(
                controller: _nameController,
                label: 'Programa',
                hint: 'Ex.: Notícias',
                icon: Icons.radio_rounded,
                validator: _validateRequired,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 18),
              _FormField(
                controller: _hostController,
                label: 'Apresentador',
                hint: 'Nome do apresentador',
                icon: Icons.person_outline_rounded,
                validator: _validateRequired,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _timeController,
                readOnly: true,
                onTap: _chooseTime,
                validator: _validateRequired,
                decoration: const InputDecoration(
                  labelText: 'Horário',
                  hintText: 'Selecione o horário',
                  prefixIcon: Icon(Icons.schedule_rounded),
                  suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _save,
                icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
                label: Text(_isEditing ? 'Salvar alterações' : 'Salvar programa'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.validator,
    required this.textCapitalization,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final String? Function(String?) validator;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      textCapitalization: textCapitalization,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
    );
  }
}
, caseSensitive: false)
        .firstMatch((value ?? '').trim());
    if (match == null) return null;

    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2) ?? '0');
    if (hour == null || minute == null || hour > 23 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  Future<void> _chooseTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      helpText: 'Selecione o horário',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _selectedTime = selected;
      _timeController.text = _formatTime(selected);
    });
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Preencha este campo.';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      RadioProgram(
        name: _nameController.text.trim(),
        host: _hostController.text.trim(),
        time: _timeController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar programa' : 'Novo programa'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              Text(
                _isEditing
                    ? 'Atualize as informações da programação.'
                    : 'Preencha os dados para incluir um programa na rádio.',
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 24),
              _FormField(
                controller: _nameController,
                label: 'Programa',
                hint: 'Ex.: Notícias',
                icon: Icons.radio_rounded,
                validator: _validateRequired,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 18),
              _FormField(
                controller: _hostController,
                label: 'Apresentador',
                hint: 'Nome do apresentador',
                icon: Icons.person_outline_rounded,
                validator: _validateRequired,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 18),
              _FormField(
                controller: _timeController,
                label: 'Horário',
                hint: 'Ex.: 8h ou 14:30',
                icon: Icons.schedule_rounded,
                validator: _validateRequired,
                textCapitalization: TextCapitalization.none,
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _save,
                icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
                label: Text(_isEditing ? 'Salvar alterações' : 'Salvar programa'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.validator,
    required this.textCapitalization,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final String? Function(String?) validator;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      textCapitalization: textCapitalization,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
    );
  }
}
