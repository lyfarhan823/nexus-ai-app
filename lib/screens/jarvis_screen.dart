import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/nexus_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/voice_waveform.dart';

/// Jarvis hands-free voice command center inspired by AntiGem.
class JarvisScreen extends StatefulWidget {
  const JarvisScreen({super.key});

  @override
  State<JarvisScreen> createState() => _JarvisScreenState();
}

class _JarvisScreenState extends State<JarvisScreen> {
  String _transcript = 'Tap the orb and speak in Hindi or English...';
  bool _autoReadReplies = true;

  Future<void> _toggleVoice() async {
    final nexus = context.read<NexusProvider>();
    if (nexus.stt.isListening) {
      await nexus.stt.stopListening();
      if (_transcript.trim().isNotEmpty &&
          !_transcript.startsWith('Tap the orb')) {
        await nexus.sendMessage(_transcript);
        if (_autoReadReplies && mounted) {
          final lastAi = nexus.activeConversation.messages.last;
          if (lastAi.content.isNotEmpty) {
            await nexus.tts.toggleSpeakMessage(
              messageId: lastAi.id,
              text: lastAi.content,
              settings: nexus.voiceSettings,
            );
          }
        }
      }
      return;
    }

    final ok = await nexus.stt.startListening(
      localeId: nexus.voiceSettings.localeId,
      onResult: (words) {
        if (mounted) setState(() => _transcript = words);
      },
    );
    if (!ok && mounted && nexus.stt.lastError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(nexus.stt.lastError!)),
      );
      nexus.stt.clearError();
    }
  }

  Future<void> _runQuick(String prompt) async {
    final nexus = context.read<NexusProvider>();
    setState(() => _transcript = prompt);
    await nexus.sendMessage(prompt);
    if (_autoReadReplies && mounted) {
      final lastAi = nexus.activeConversation.messages.last;
      if (lastAi.content.isNotEmpty) {
        await nexus.tts.toggleSpeakMessage(
          messageId: lastAi.id,
          text: lastAi.content,
          settings: nexus.voiceSettings,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final nexus = context.watch<NexusProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Jarvis Voice'),
        actions: [
          Row(
            children: [
              const Text(
                'Auto-TTS',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              Switch(
                value: _autoReadReplies,
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.primary,
                onChanged: (v) => setState(() => _autoReadReplies = v),
              ),
            ],
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([nexus.stt, nexus.tts]),
        builder: (context, _) {
          final listening = nexus.stt.isListening;
          final speaking = nexus.tts.isSpeaking;

          return Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Spacer(),
                // Glowing Light-Mode Jarvis Orb
                GestureDetector(
                  onTap: _toggleVoice,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    width: listening || speaking ? 168 : 150,
                    height: listening || speaking ? 168 : 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: listening
                          ? const LinearGradient(
                              colors: [Color(0xFFEF4444), Color(0xFFF97316)],
                            )
                          : AppColors.heroGradient,
                      boxShadow: [
                        BoxShadow(
                          color: (listening
                                  ? const Color(0xFFEF4444)
                                  : AppColors.primary)
                              .withValues(alpha: 0.34),
                          blurRadius: listening || speaking ? 42 : 28,
                          spreadRadius: listening ? 8 : 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      listening
                          ? Icons.stop_rounded
                          : speaking
                              ? Icons.graphic_eq_rounded
                              : Icons.mic_rounded,
                      size: 56,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                VoiceWaveform(
                  active: listening || speaking,
                  barCount: 30,
                  height: 30,
                ),
                const SizedBox(height: 18),
                Text(
                  listening
                      ? 'Listening (${nexus.voiceSettings.localeId})...'
                      : speaking
                          ? 'Jarvis Speaking...'
                          : 'Jarvis Ready',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.borderSoft),
                    boxShadow: AppShadows.card,
                  ),
                  child: Text(
                    _transcript,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ),
                const Spacer(),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Quick Voice Actions',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Hindi Intro'),
                      onPressed: () => _runQuick('Mujhe Hindi me apna intro batao'),
                    ),
                    ActionChip(
                      label: const Text('Check Build APK'),
                      onPressed: () => _runQuick('Check my Android APK build status'),
                    ),
                    ActionChip(
                      label: const Text('Sync Memories'),
                      onPressed: () => _runQuick('Show my active memories'),
                    ),
                    ActionChip(
                      label: const Text('Deploy Check'),
                      onPressed: () => _runQuick('Check my Vercel & Render deploy status'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}
