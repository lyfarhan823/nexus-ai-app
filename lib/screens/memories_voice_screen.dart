import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../state/nexus_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/memory_editor_sheet.dart';
import '../widgets/voice_waveform.dart';

/// Screen 06: Memories & Voice Settings matching the Nexus AI design sheet.
class MemoriesVoiceScreen extends StatelessWidget {
  const MemoriesVoiceScreen({
    super.key,
    required this.onOpenDrawer,
  });

  final VoidCallback onOpenDrawer;

  static const List<({String id, String label})> _locales = [
    (id: 'hi-IN', label: 'Nexus AI - Hindi & English Natural'),
    (id: 'en-IN', label: 'English (India) Natural'),
    (id: 'en-US', label: 'English (US) Clear'),
    (id: 'en-GB', label: 'English (UK) Studio'),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NexusProvider>();
    final voice = provider.voiceSettings;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: onOpenDrawer,
        ),
        title: const Text('Memory Bank'),
        actions: [
          TextButton.icon(
            onPressed: () => showMemoryEditorSheet(context),
            icon: const Icon(Icons.add_rounded, size: 19),
            label: const Text('Add'),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          // Hero Summary Card
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppShadows.primaryGlow,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Personal Memory & Voice Studio',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${provider.memories.where((m) => m.enabled).length} active memories • ${voice.speechSpeed.toStringAsFixed(1)}x ${voice.gender} voice',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Memory Cards Section
          ...provider.memories.map(
            (memory) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MemoryCard(
                item: memory,
                onToggle: () => provider.toggleMemory(memory.id),
                onEdit: () => showMemoryEditorSheet(context, existing: memory),
                onDelete: () => provider.deleteMemory(memory.id),
              ),
            ),
          ),

          if (provider.memories.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.card),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: const Center(
                child: Text(
                  'No memories yet. Tap + Add to store preferences.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),

          const SizedBox(height: 14),

          // Voice Synthesis & Speech Section Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.borderSoft),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Voice Synthesis & Speech',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Configure Hindi & English Text-to-Speech and Voice Input.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),

                // Language / Accent Dropdown
                DropdownButtonFormField<String>(
                  initialValue: _locales.any((l) => l.id == voice.localeId)
                      ? voice.localeId
                      : _locales.first.id,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Language & Accent',
                    prefixIcon: Icon(
                      Icons.translate_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  items: _locales
                      .map(
                        (l) => DropdownMenuItem(
                          value: l.id,
                          child: Text(
                            l.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (id) {
                    if (id == null) return;
                    final match = _locales.firstWhere((l) => l.id == id);
                    provider.updateVoiceSettings(
                      voice.copyWith(
                        localeId: match.id,
                        localeLabel: match.label,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 18),

                // Voice Gender Selector (Male | Female)
                const Text(
                  'Voice',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: ['Male', 'Female'].map((gender) {
                      final selected = voice.gender == gender;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => provider.updateVoiceSettings(
                            voice.copyWith(gender: gender),
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.surface
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(11),
                              boxShadow: selected ? AppShadows.card : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              gender,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 20),

                // Speech Speed Slider (0.8x to 2.0x)
                Row(
                  children: [
                    const Text(
                      'Speech Speed',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceIndigoTint,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        '${voice.speechSpeed.toStringAsFixed(1)}x',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: AppColors.surfaceSubtle,
                    thumbColor: AppColors.primary,
                    overlayColor: AppColors.primary.withValues(alpha: 0.14),
                  ),
                  child: Slider(
                    value: voice.speechSpeed.clamp(0.8, 2.0),
                    min: 0.8,
                    max: 2.0,
                    divisions: 12,
                    onChanged: (v) => provider.updateVoiceSettings(
                      voice.copyWith(speechSpeed: double.parse(v.toStringAsFixed(1))),
                    ),
                  ),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '0.8x',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                    ),
                    Text(
                      '2.0x',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Wake-word Toggle
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Wake-word',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Enable "Hey Nexus" quick trigger preference',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: voice.wakeWordEnabled,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.primary,
                      onChanged: (v) => provider.updateVoiceSettings(
                        voice.copyWith(wakeWordEnabled: v),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Listen Sample Button with live TTS waveform
                ListenableBuilder(
                  listenable: provider.tts,
                  builder: (context, _) {
                    final playingSample =
                        provider.tts.activeMessageId == '__voice_sample__' &&
                            provider.tts.isSpeaking;
                    return Column(
                      children: [
                        if (playingSample) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: VoiceWaveform(
                              active: true,
                              barCount: 28,
                              height: 24,
                            ),
                          ),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                provider.tts.speakSample(provider.voiceSettings),
                            icon: Icon(
                              playingSample
                                  ? Icons.stop_rounded
                                  : Icons.volume_up_rounded,
                              color: AppColors.primary,
                            ),
                            label: Text(
                              playingSample ? 'Stop Sample' : 'Listen Sample',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: playingSample
                                  ? AppColors.surfaceIndigoTint
                                  : AppColors.surface,
                              side: BorderSide(
                                color: playingSample
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.control),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final MemoryItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(
          color: item.enabled
              ? AppColors.primary.withValues(alpha: 0.16)
              : AppColors.borderSoft,
        ),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.content,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: item.enabled,
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.primary,
                onChanged: (_) => onToggle(),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  item.categoryLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                tooltip: 'Edit memory',
                onPressed: onEdit,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColors.error,
                ),
                tooltip: 'Delete memory',
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
