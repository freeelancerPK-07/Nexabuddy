import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/buddy_theme.dart';
import '../../device/widgets/device_hub_sheet.dart';

enum _AiSection { replies, recordings, transcripts }

class _ReplyDraft {
  _ReplyDraft({
    required this.app,
    required this.sender,
    required this.subject,
    required this.preview,
    required this.draft,
    required this.time,
    required this.badgeBg,
    required this.badgeFg,
    required this.icon,
  });

  final String app;
  final String sender;
  final String subject;
  final String preview;
  String draft;
  final String time;
  final Color badgeBg;
  final Color badgeFg;
  final IconData icon;
}

class _AudioRecording {
  _AudioRecording({
    required this.title,
    required this.date,
    required this.duration,
    required this.size,
  });

  String title;
  final String date;
  final String duration;
  final String size;
}

class AiAgentScreen extends StatefulWidget {
  const AiAgentScreen({super.key});

  @override
  State<AiAgentScreen> createState() => _AiAgentScreenState();
}

class _AiAgentScreenState extends State<AiAgentScreen> {
  static const Color _ink = Color(0xFF14161A);
  static const Color _bg = Color(0xFFF6F3EF);
  static const Color _lime = Color(0xFFD6E89F);

  _AiSection _section = _AiSection.replies;
  bool _privacyHidePreviews = true;
  bool _isSyncing = false;
  int? _playingIndex;

  final List<_ReplyDraft> _replies = [
    _ReplyDraft(
      app: 'WhatsApp',
      sender: 'Arjun',
      subject: 'Meeting time update',
      preview: 'Can we move the design review to 4:00 PM today?',
      draft: "In a focus block right now — 4:00 PM works great, I'll be there.",
      time: '4m ago',
      badgeBg: const Color(0xFFE5F6EC),
      badgeFg: const Color(0xFF1B8A4B),
      icon: Icons.chat_bubble_outline_rounded,
    ),
    _ReplyDraft(
      app: 'Gmail',
      sender: 'Product Team',
      subject: 'Re: Final onboarding mockups',
      preview: 'Attached the revised specs for sign-off before sprint.',
      draft: 'Thanks team! Reviewing after my deep work session and will confirm by 6 PM.',
      time: '18m ago',
      badgeBg: const Color(0xFFFDECE9),
      badgeFg: const Color(0xFFC24332),
      icon: Icons.mail_outline_rounded,
    ),
  ];

  final List<_AudioRecording> _recordings = [
    _AudioRecording(
      title: 'Product Sync Recording',
      date: 'Today · 10:30 AM',
      duration: '24:18',
      size: '18.4 MB',
    ),
    _AudioRecording(
      title: 'Client Architecture Call',
      date: 'Yesterday · 4:15 PM',
      duration: '41:05',
      size: '31.2 MB',
    ),
    _AudioRecording(
      title: 'Daily Standup Notes',
      date: 'Mon · 9:30 AM',
      duration: '11:42',
      size: '8.9 MB',
    ),
  ];

  String _transcriptText =
      'Arjun: Let us finalize the onboarding flow with the warm cream theme and keep Wi-Fi setup inside Device Hub.\n\n'
      'Pradeep: Agreed. We will also enable hardware snooze lock during Strict Focus and auto-restore settings after calendar meetings.\n\n'
      'Sneha: I will update the test checklist and prepare the demo deck before Friday.';

  final List<({String text, bool done})> _actionItems = [
    (text: 'Move Wi-Fi provisioning inside Device Hub', done: true),
    (text: 'Finalize Strict Focus emergency contact rules', done: false),
    (text: 'Share demo build with product team by Friday', done: false),
  ];

  static const _keyDecisions = <String>[
    'Keep Connect Device screen minimal with QR + Bluetooth only.',
    'Require explicit user approval before AI sends any reply.',
  ];

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _syncAudio() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (!mounted) return;
    setState(() => _isSyncing = false);
    _showSnack('Buddy audio & drafts synced.');
  }

  void _editDraft(int index) {
    final item = _replies[index];
    final controller = TextEditingController(text: item.draft);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              12,
              22,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 22,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sheetHandle(),
                const SizedBox(height: 18),
                Text(
                  'Edit ${item.app} Reply',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  maxLines: 4,
                  autofocus: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: _bg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final text = controller.text.trim();
                    if (text.isNotEmpty) {
                      setState(() => item.draft = text);
                    }
                    Navigator.of(sheetContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Save Draft'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openRecordingMenu(int index) {
    final rec = _recordings[index];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sheetHandle(),
                const SizedBox(height: 16),
                Text(
                  rec.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.edit_outlined, color: _ink),
                  title: const Text('Rename Recording'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _renameRecording(index);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.ios_share_rounded, color: _ink),
                  title: const Text('Export Audio (M4A)'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _showSnack('Exported "${rec.title}" successfully.');
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFBA4232),
                  ),
                  title: const Text(
                    'Delete Recording',
                    style: TextStyle(color: Color(0xFFBA4232)),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    setState(() {
                      if (_playingIndex == index) _playingIndex = null;
                      _recordings.removeAt(index);
                    });
                    _showSnack('Recording deleted.');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _renameRecording(int index) {
    final controller = TextEditingController(text: _recordings[index].title);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              12,
              22,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 22,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sheetHandle(),
                const SizedBox(height: 18),
                Text(
                  'Rename Recording',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: _bg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final text = controller.text.trim();
                    if (text.isNotEmpty) {
                      setState(() => _recordings[index].title = text);
                    }
                    Navigator.of(sheetContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Save Name'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _editTranscript() {
    final controller = TextEditingController(text: _transcriptText);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              12,
              22,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 22,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sheetHandle(),
                const SizedBox(height: 18),
                Text(
                  'Edit Transcript',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  maxLines: 7,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: _bg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final text = controller.text.trim();
                    if (text.isNotEmpty) {
                      setState(() => _transcriptText = text);
                    }
                    Navigator.of(sheetContext).pop();
                    _showSnack('Transcript updated.');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Save Changes'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sheetHandle() {
    return Center(
      child: Container(
        width: 38,
        height: 4,
        decoration: BoxDecoration(
          color: BuddyColors.borderStrong,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Matching pastel lavender -> peach -> off-white top glow
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 290,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFEEE2F7),
                  Color(0xFFFAE8DF),
                  Color(0xFFF6F3EF),
                ],
                stops: [0.0, 0.52, 1.0],
              ),
            ),
          ),
        ),

        SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 118),
            children: [
              // Top Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Agent',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.6,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 6.5,
                              height: 6.5,
                              decoration: const BoxDecoration(
                                color: BuddyColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Buddy Mic · Synced',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: BuddyColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.white.withValues(alpha: 0.90),
                    shape: const StadiumBorder(
                      side: BorderSide(color: Color(0xFFECE8E1)),
                    ),
                    child: InkWell(
                      onTap: () => DeviceHubSheet.show(context),
                      customBorder: const StadiumBorder(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: BuddyColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'Buddy · 94%',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.2,
                                fontWeight: FontWeight.w600,
                                color: _ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Signature Dark AI Overview Hero Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF282B31), Color(0xFF1A1C20)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'AI Assistant Ready',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _syncAudio,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _isSyncing
                                    ? const SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 1.8,
                                          color: _lime,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.sync_rounded,
                                        size: 14,
                                        color: _lime,
                                      ),
                                const SizedBox(width: 5),
                                Text(
                                  _isSyncing ? 'Syncing' : 'Sync Audio',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _DarkMetric(
                          value: '${_replies.length}',
                          label: 'Draft Replies',
                        ),
                        _DarkMetric(
                          value: '${_recordings.length}',
                          label: 'Recordings',
                        ),
                        _DarkMetric(
                          value:
                              '${_actionItems.where((a) => !a.done).length}',
                          label: 'Open Actions',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.verified_user_outlined,
                            size: 15,
                            color: _lime,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Approval required before any reply is sent',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.4,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // 3-tab Segmented Switcher
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFECE8E1)),
                ),
                child: Row(
                  children: [
                    _SectionPill(
                      label: 'Replies',
                      selected: _section == _AiSection.replies,
                      onTap: () =>
                          setState(() => _section = _AiSection.replies),
                    ),
                    _SectionPill(
                      label: 'Recordings',
                      selected: _section == _AiSection.recordings,
                      onTap: () =>
                          setState(() => _section = _AiSection.recordings),
                    ),
                    _SectionPill(
                      label: 'Transcripts',
                      selected: _section == _AiSection.transcripts,
                      onTap: () =>
                          setState(() => _section = _AiSection.transcripts),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Dynamic Section Body
              switch (_section) {
                _AiSection.replies => _buildRepliesSection(),
                _AiSection.recordings => _buildRecordingsSection(),
                _AiSection.transcripts => _buildTranscriptsSection(),
              },
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRepliesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_replies.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 34),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFECE8E1)),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 32,
                  color: BuddyColors.success,
                ),
                const SizedBox(height: 8),
                Text(
                  'All caught up — no drafts waiting',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
              ],
            ),
          )
        else
          ...List.generate(_replies.length, (i) {
            final item = _replies[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFECE8E1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: item.badgeBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(item.icon, size: 13, color: item.badgeFg),
                              const SizedBox(width: 5),
                              Text(
                                item.app,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: item.badgeFg,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.sender,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: _ink,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          item.time,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.2,
                            color: BuddyColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.subject,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _privacyHidePreviews
                          ? 'Preview hidden during active focus mode'
                          : item.preview,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.2,
                        color: BuddyColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _bg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI SUGGESTED REPLY',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                              color: BuddyColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.draft,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.8,
                              height: 1.42,
                              color: _ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => _editDraft(i),
                          style: TextButton.styleFrom(
                            foregroundColor: _ink,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: const Text('Edit'),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() => _replies.removeAt(i));
                            _showSnack('Draft rejected.');
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFBA4232),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: const Text('Reject'),
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () {
                            final app = item.app;
                            setState(() => _replies.removeAt(i));
                            _showSnack('Reply sent via $app.');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _ink,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            'Approve & Send',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),

        const SizedBox(height: 6),

        // Notification Privacy control (#10)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFECE8E1)),
          ),
          child: Row(
            children: [
              const Icon(Icons.visibility_off_outlined, size: 19, color: _ink),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notification Privacy',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                    Text(
                      'Hide message previews on lock screen',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.6,
                        color: BuddyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _privacyHidePreviews,
                activeTrackColor: _ink,
                onChanged: (v) => setState(() => _privacyHidePreviews = v),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecordingsSection() {
    if (_recordings.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 34),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFECE8E1)),
        ),
        child: Center(
          child: Text(
            'No recordings synced yet.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              color: BuddyColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return Column(
      children: List.generate(_recordings.length, (i) {
        final rec = _recordings[i];
        final playing = _playingIndex == i;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFECE8E1)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: playing ? _lime : _ink,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: () {
                          setState(() => _playingIndex = playing ? null : i);
                        },
                        icon: Icon(
                          playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: playing ? _ink : Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rec.title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: _ink,
                            ),
                          ),
                          Text(
                            '${rec.date} · ${rec.duration} · ${rec.size}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.8,
                              color: BuddyColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openRecordingMenu(i),
                      icon: const Icon(
                        Icons.more_horiz_rounded,
                        color: BuddyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: playing ? 0.42 : 0.0,
                    minHeight: 5,
                    backgroundColor: const Color(0xFFEDE8E0),
                    valueColor: const AlwaysStoppedAnimation<Color>(_ink),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTranscriptsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // AI Summary Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFECE8E1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Meeting Summary',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _lime,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Product Sync',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Aligned on minimal cream onboarding, moving Wi-Fi provisioning into Device Hub, and requiring user approval for AI replies.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  height: 1.48,
                  color: BuddyColors.textSecondary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Action Items Card (Checkable)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFECE8E1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Action Items',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 10),
              ...List.generate(_actionItems.length, (i) {
                final item = _actionItems[i];
                return InkWell(
                  onTap: () {
                    setState(() {
                      _actionItems[i] = (text: item.text, done: !item.done);
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: item.done ? _ink : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: item.done
                                  ? _ink
                                  : BuddyColors.borderStrong,
                              width: 1.4,
                            ),
                          ),
                          child: item.done
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 13,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.text,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: item.done ? BuddyColors.textMuted : _ink,
                              decoration: item.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Key Decisions Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFECE8E1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Key Decisions',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 10),
              ..._keyDecisions.map(
                (decision) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Icon(Icons.circle, size: 6, color: _ink),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          decision,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            height: 1.4,
                            color: BuddyColors.textSecondary,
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

        const SizedBox(height: 12),

        // Editable Speech-to-Text Transcript Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFECE8E1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Transcript',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _editTranscript,
                    child: Text(
                      'Edit',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                _transcriptText,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.8,
                  height: 1.5,
                  color: BuddyColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DarkMetric extends StatelessWidget {
  const _DarkMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white.withValues(alpha: 0.58),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionPill extends StatelessWidget {
  const _SectionPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF14161A) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.6,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : BuddyColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
