import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'experience_editor.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Portfolio Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8FB),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            side: BorderSide(color: Color(0xFFE5E7EB)),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data == null) {
          return const SignInPage();
        }
        return const AdminShell();
      },
    );
  }
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _googleLoading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
    } on FirebaseAuthException catch (error) {
      setState(() => _error = error.message ?? error.code);
    } catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _googleLoading = true;
      _error = null;
    });
    try {
      final provider = GoogleAuthProvider()
        ..setCustomParameters({'prompt': 'select_account'});
      await FirebaseAuth.instance.signInWithPopup(provider);
    } on FirebaseAuthException catch (error) {
      setState(() => _error = error.message ?? error.code);
    } catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _googleLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Portfolio Admin',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Sign in with the Google account allowed in Firebase.'),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _googleLoading || _loading
                        ? null
                        : _signInWithGoogle,
                    icon: _googleLoading
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.account_circle_outlined),
                    label: Text(
                      _googleLoading ? 'Opening Google...' : 'Continue with Google',
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'or',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    onSubmitted: (_) => _loading ? null : _signIn(),
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _loading || _googleLoading ? null : _signIn,
                    icon: _loading
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.login),
                    label: Text(_loading ? 'Signing in...' : 'Sign in'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [ProjectsPage(), ProfilePage(), LeadsPage()];
    final destinations = const [
      NavigationDestination(icon: Icon(Icons.work_outline), label: 'Projects'),
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
      NavigationDestination(icon: Icon(Icons.mark_email_unread_outlined), label: 'Leads'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio Admin'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(child: Text(FirebaseAuth.instance.currentUser?.email ?? '')),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 960) {
            return Row(
              children: [
                NavigationRail(
                  extended: true,
                  selectedIndex: _index,
                  destinations: destinations
                      .map((item) => NavigationRailDestination(
                            icon: item.icon,
                            label: Text(item.label),
                          ))
                      .toList(),
                  onDestinationSelected: (value) => setState(() => _index = value),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: pages[_index]),
              ],
            );
          }
          return pages[_index];
        },
      ),
      bottomNavigationBar: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 960) {
            return const SizedBox.shrink();
          }
          return NavigationBar(
            selectedIndex: _index,
            destinations: destinations,
            onDestinationSelected: (value) => setState(() => _index = value),
          );
        },
      ),
    );
  }
}

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  CollectionReference<Map<String, dynamic>> get _projects =>
      FirebaseFirestore.instance.collection('projects');

  @override
  Widget build(BuildContext context) {
    return AdminPageScaffold(
      title: 'Projects',
      action: FilledButton.icon(
        onPressed: () => _openProjectEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Add project'),
      ),
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _projects.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorPanel(message: snapshot.error.toString());
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const EmptyPanel(message: 'No projects yet.');
          }
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              return Card(
                child: ListTile(
                  title: Text(_asText(data['title'], doc.id)),
                  subtitle: Text(_asText(data['subtitle'], 'No subtitle')),
                  leading: const Icon(Icons.folder_copy_outlined),
                  trailing: Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        tooltip: 'Edit',
                        onPressed: () => _openProjectEditor(context, doc: doc),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        onPressed: () => _deleteProject(context, doc),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openProjectEditor(
    BuildContext context, {
    DocumentSnapshot<Map<String, dynamic>>? doc,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => ProjectEditorDialog(doc: doc),
    );
  }

  Future<void> _deleteProject(
    BuildContext context,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete project?'),
        content: Text('This will remove "${_asText(doc.data()?['title'], doc.id)}".'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      await doc.reference.delete();
    }
  }
}

class ProjectEditorDialog extends StatefulWidget {
  const ProjectEditorDialog({this.doc, super.key});

  final DocumentSnapshot<Map<String, dynamic>>? doc;

  @override
  State<ProjectEditorDialog> createState() => _ProjectEditorDialogState();
}

class _ProjectEditorDialogState extends State<ProjectEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _id;
  late final Map<String, TextEditingController> _fields;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final data = widget.doc?.data() ?? const <String, dynamic>{};
    _id = TextEditingController(text: widget.doc?.id ?? '');
    _fields = {
      'title': TextEditingController(text: _asText(data['title'])),
      'subtitle': TextEditingController(text: _asText(data['subtitle'])),
      'description': TextEditingController(text: _asText(data['description'])),
      'challenge': TextEditingController(text: _asText(data['challenge'])),
      'solution': TextEditingController(text: _asText(data['solution'])),
      'impact': TextEditingController(text: _asText(data['impact'])),
      'techStack': TextEditingController(text: _joinList(data['techStack'])),
      'videoUrl': TextEditingController(text: _asText(data['videoUrl'])),
      'coverUrl': TextEditingController(text: _asText(data['coverUrl'])),
      'imageUrls': TextEditingController(text: _joinList(data['imageUrls'])),
      'githubUrl': TextEditingController(text: _asText(data['githubUrl'])),
      'demoUrl': TextEditingController(text: _asText(data['demoUrl'])),
      'apkUrl': TextEditingController(text: _asText((data['apkData'] as Map?)?['url'])),
      'apkVersion': TextEditingController(text: _asText((data['apkData'] as Map?)?['version'])),
      'apkSize': TextEditingController(text: _asText((data['apkData'] as Map?)?['size'])),
      'apkDate': TextEditingController(text: _asText((data['apkData'] as Map?)?['date'])),
    };
  }

  @override
  void dispose() {
    _id.dispose();
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final documentId = _slug(_id.text).isEmpty
        ? _slug(_text('title'))
        : _slug(_id.text);
    final apkData = {
      'url': _text('apkUrl'),
      'version': _text('apkVersion'),
      'size': _text('apkSize'),
      'date': _text('apkDate'),
    };
    final payload = {
      'title': _text('title'),
      'subtitle': _text('subtitle'),
      'description': _text('description'),
      'challenge': _text('challenge'),
      'solution': _text('solution'),
      'impact': _text('impact'),
      'techStack': _splitLines(_text('techStack')),
      'videoUrl': _text('videoUrl'),
      'coverUrl': _text('coverUrl'),
      'imageUrls': _splitLines(_text('imageUrls')),
      'githubUrl': _text('githubUrl'),
      'demoUrl': _text('demoUrl'),
      'apkData': apkData,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    try {
      await FirebaseFirestore.instance
          .collection('projects')
          .doc(documentId)
          .set(payload, SetOptions(merge: true));
      if (mounted) {
        Navigator.pop(context);
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        setState(() {
          _error = '${error.code}: ${error.message ?? error.plugin}';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String _text(String key) => _fields[key]!.text.trim();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.doc == null ? 'Add project' : 'Edit project'),
      content: SizedBox(
        width: 760,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _id,
                  enabled: widget.doc == null,
                  decoration: const InputDecoration(
                    labelText: 'Document ID',
                    helperText: 'Leave blank to generate it from the title',
                  ),
                ),
                const SizedBox(height: 12),
                AdminTextField(controller: _fields['title']!, label: 'Title', required: true),
                AdminTextField(controller: _fields['subtitle']!, label: 'Subtitle'),
                AdminTextField(controller: _fields['description']!, label: 'Description', lines: 3),
                AdminTextField(controller: _fields['challenge']!, label: 'Challenge', lines: 3),
                AdminTextField(controller: _fields['solution']!, label: 'Solution', lines: 3),
                AdminTextField(controller: _fields['impact']!, label: 'Impact', lines: 3),
                AdminTextField(controller: _fields['techStack']!, label: 'Tech stack', lines: 4, helper: 'One item per line'),
                AdminTextField(controller: _fields['coverUrl']!, label: 'Project card cover URL', helper: 'Use a 4:3 image, such as 1200 × 900 pixels'),
                AdminTextField(controller: _fields['imageUrls']!, label: 'Project detail image URLs', lines: 4, helper: 'One URL per line'),
                AdminTextField(controller: _fields['videoUrl']!, label: 'Video URL'),
                AdminTextField(controller: _fields['githubUrl']!, label: 'GitHub URL'),
                AdminTextField(controller: _fields['demoUrl']!, label: 'Demo URL'),
                const Divider(height: 28),
                AdminTextField(controller: _fields['apkUrl']!, label: 'APK URL'),
                AdminTextField(controller: _fields['apkVersion']!, label: 'APK version'),
                AdminTextField(controller: _fields['apkSize']!, label: 'APK size'),
                AdminTextField(controller: _fields['apkDate']!, label: 'APK date'),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.save_outlined),
          label: Text(_saving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{
    'name': TextEditingController(),
    'role': TextEditingController(),
    'summary': TextEditingController(),
    'location': TextEditingController(),
    'email': TextEditingController(),
    'phone': TextEditingController(),
    'resumeUrl': TextEditingController(),
    'githubUrl': TextEditingController(),
    'linkedInUrl': TextEditingController(),
    'contactIntro': TextEditingController(),
    'aboutIntro': TextEditingController(),
    'aboutImageUrl': TextEditingController(),
    'skills': TextEditingController(),
    'aboutItems': TextEditingController(),
  };
  final _experiences = <ExperienceDraft>[];
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load(DocumentSnapshot<Map<String, dynamic>> doc) async {
    if (_loaded || !doc.exists) {
      _loaded = true;
      return;
    }
    final data = doc.data()!;
    for (final key in ['name', 'role', 'summary', 'location', 'email', 'phone', 'resumeUrl', 'githubUrl', 'linkedInUrl', 'contactIntro']) {
      _fields[key]!.text = _asText(data[key]);
    }
    _fields['aboutImageUrl']!.text = _asText(data['aboutImageUrl']);
    _fields['aboutIntro']!.text = _asText(
      data['aboutIntro'],
      'I’m pursuing a BE in Information Science. I’ve mentored students in Flutter and contributed to TechHub and GLUG workshops and ideathons.',
    );
    _fields['skills']!.text = _joinList(data['skills']);
    _fields['aboutItems']!.text = _encodeAbout(data['aboutItems']);
    final experiences = data['experiences'];
    if (experiences is Iterable) {
      _experiences.addAll(experiences.whereType<Map>().map(ExperienceDraft.fromMap));
    }
    _loaded = true;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _saving = true);
    final payload = {
      for (final key in ['name', 'role', 'summary', 'location', 'email', 'phone', 'resumeUrl', 'githubUrl', 'linkedInUrl', 'contactIntro'])
        key: _fields[key]!.text.trim(),
      'aboutImageUrl': _fields['aboutImageUrl']!.text.trim(),
      'aboutIntro': _fields['aboutIntro']!.text.trim(),
      'skills': _splitLines(_fields['skills']!.text),
      'aboutItems': _parseAbout(_fields['aboutItems']!.text),
      'experiences': _experiences.map((experience) => experience.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    try {
      await FirebaseFirestore.instance.collection('portfolio').doc('profile').set(
            payload,
            SetOptions(merge: true),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved')));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('portfolio').doc('profile').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return AdminPageScaffold(title: 'Profile', child: ErrorPanel(message: snapshot.error.toString()));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        _load(snapshot.data!);
        return AdminPageScaffold(
          title: 'Profile',
          action: FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.save_outlined),
            label: Text(_saving ? 'Saving...' : 'Save profile'),
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(width: 360, child: AdminTextField(controller: _fields['name']!, label: 'Name', required: true)),
                      SizedBox(width: 360, child: AdminTextField(controller: _fields['role']!, label: 'Role', required: true)),
                      SizedBox(width: 360, child: AdminTextField(controller: _fields['location']!, label: 'Location')),
                      SizedBox(width: 360, child: AdminTextField(controller: _fields['email']!, label: 'Email')),
                      SizedBox(width: 360, child: AdminTextField(controller: _fields['phone']!, label: 'Phone')),
                      SizedBox(width: 360, child: AdminTextField(controller: _fields['resumeUrl']!, label: 'Resume URL')),
                      SizedBox(width: 360, child: AdminTextField(controller: _fields['githubUrl']!, label: 'GitHub URL')),
                      SizedBox(width: 360, child: AdminTextField(controller: _fields['linkedInUrl']!, label: 'LinkedIn URL')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AdminTextField(controller: _fields['summary']!, label: 'Summary', lines: 3),
                  AdminTextField(controller: _fields['contactIntro']!, label: 'Contact intro', lines: 2),
                  AdminTextField(controller: _fields['skills']!, label: 'Skills', lines: 8, helper: 'One skill per line'),
                  AdminTextField(controller: _fields['aboutImageUrl']!, label: 'About portrait URL', helper: 'Leave blank to use the default portrait'),
                  AdminTextField(controller: _fields['aboutIntro']!, label: 'About introduction', lines: 4),
                  AdminTextField(controller: _fields['aboutItems']!, label: 'About items', lines: 8, helper: 'Use: Title | Body, one item per line'),
                  ExperienceEditor(
                    experiences: _experiences,
                    enabled: !_saving,
                    onAdd: () => setState(() => _experiences.add(ExperienceDraft())),
                    onRemove: (experience) => setState(() => _experiences.remove(experience)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class LeadsPage extends StatelessWidget {
  const LeadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final query = FirebaseFirestore.instance
        .collection('leads')
        .orderBy('createdAt', descending: true);
    return AdminPageScaffold(
      title: 'People trying to contact you',
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: query.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorPanel(message: snapshot.error.toString());
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const EmptyPanel(message: 'No contact messages yet.');
          }
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final createdAt = data['createdAt'] is Timestamp
                  ? DateFormat('dd MMM yyyy, hh:mm a').format((data['createdAt'] as Timestamp).toDate())
                  : 'No date';
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            _asText(data['name'], 'Unknown'),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Chip(label: Text(_asText(data['email'], 'No email'))),
                          Text(createdAt, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SelectableText(_asText(data['message'], 'No message')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class AdminPageScaffold extends StatelessWidget {
  const AdminPageScaffold({
    required this.title,
    required this.child,
    this.action,
    super.key,
  });

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              if (action != null) action!,
            ],
          ),
          const SizedBox(height: 16),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class AdminTextField extends StatelessWidget {
  const AdminTextField({
    required this.controller,
    required this.label,
    this.lines = 1,
    this.required = false,
    this.helper,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final int lines;
  final bool required;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: lines,
        decoration: InputDecoration(labelText: label, helperText: helper),
        validator: required
            ? (value) => (value?.trim().isEmpty ?? true) ? 'Required' : null
            : null,
      ),
    );
  }
}

class EmptyPanel extends StatelessWidget {
  const EmptyPanel({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(message));
  }
}

class ErrorPanel extends StatelessWidget {
  const ErrorPanel({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      ),
    );
  }
}

String _asText(Object? value, [String fallback = '']) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? fallback : text;
}

String _joinList(Object? value) {
  if (value is! Iterable) {
    return '';
  }
  return value.map((item) => item.toString()).join('\n');
}

List<String> _splitLines(String value) {
  return value
      .split(RegExp(r'[\n,]'))
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
}

String _slug(String value) {
  return value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

String _encodeAbout(Object? value) {
  if (value is! Iterable) {
    return '';
  }
  return value
      .whereType<Map>()
      .map((item) => '${_asText(item['title'])} | ${_asText(item['body'])}')
      .join('\n');
}

List<Map<String, String>> _parseAbout(String value) {
  return value.split('\n').map((line) {
    final parts = line.split('|').map((part) => part.trim()).toList();
    if (parts.length < 2 || parts[0].isEmpty || parts.sublist(1).join('|').trim().isEmpty) {
      return null;
    }
    return {'title': parts[0], 'body': parts.sublist(1).join('|').trim()};
  }).whereType<Map<String, String>>().toList();
}
