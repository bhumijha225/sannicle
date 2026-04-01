import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../../services/theme_provider.dart';
import '../../services/audio_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  double _speechRate = 0.45;
  double _speechPitch = 1.0;
  bool _isMaleVoice = false;

  @override
  void initState() {
    super.initState();
    _loadVoiceSettings();
  }

  Future<void> _loadVoiceSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _speechRate = prefs.getDouble('tts_speech_rate') ?? 0.45;
      _speechPitch = prefs.getDouble('tts_pitch') ?? 1.0;
      _isMaleVoice = prefs.getBool('tts_voice_male') ?? false;
    });
  }

  Future<void> _saveRate(double rate) async {
    setState(() => _speechRate = rate);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('tts_speech_rate', rate);
    try {
      ref.read(audioHandlerProvider).setSpeechRate(rate);
    } catch (_) {}
  }

  Future<void> _savePitch(double pitch) async {
    setState(() => _speechPitch = pitch);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('tts_pitch', pitch);
    try {
      ref.read(audioHandlerProvider).setPitch(pitch);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "Settings & Dispatch Preferences",
          style: AppTheme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            fontSize: 14,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
        children: [
          const DoubleVintageDivider(),
          const SizedBox(height: 16),
          
          _buildSectionHeader("Visual Style"),
          const VintageDivider(thickness: 1.0, spacing: 8.0),
          ListTile(
            title: Text("Parchment Mode", style: AppTheme.textTheme.bodyLarge),
            subtitle: Text("Classic Light or Charcoal Dark display", style: AppTheme.textTheme.bodyMedium),
            trailing: Switch(
              value: themeMode == ThemeMode.dark,
              onChanged: (value) {
                ref.read(themeProvider.notifier).toggleTheme();
              },
              activeThumbColor: theme.colorScheme.primary,
            ),
          ),

          const SizedBox(height: 32),
          _buildSectionHeader("AI Voice Controls"),
          const VintageDivider(thickness: 1.0, spacing: 8.0),
          
          // Speech Rate
          ListTile(
            title: Text("Speech Rate", style: AppTheme.textTheme.bodyLarge),
            subtitle: Text(_speedLabel(_speechRate), style: AppTheme.textTheme.bodyMedium),
          ),
          Slider(
            value: _speechRate,
            min: 0.2,
            max: 1.0,
            divisions: 8,
            label: '${_speechRate.toStringAsFixed(2)}x',
            activeColor: theme.colorScheme.primary,
            inactiveColor: theme.colorScheme.primary.withValues(alpha: 0.2),
            onChanged: (value) => _saveRate(value),
          ),
          
          const SizedBox(height: 8),
          
          // Pitch
          ListTile(
            title: Text("Voice Pitch", style: AppTheme.textTheme.bodyLarge),
            subtitle: Text(_pitchLabel(_speechPitch), style: AppTheme.textTheme.bodyMedium),
          ),
          Slider(
            value: _speechPitch,
            min: 0.5,
            max: 2.0,
            divisions: 6,
            label: _speechPitch.toStringAsFixed(1),
            activeColor: theme.colorScheme.primary,
            inactiveColor: theme.colorScheme.primary.withValues(alpha: 0.2),
            onChanged: (value) => _savePitch(value),
          ),

          const SizedBox(height: 8),

          ListTile(
            title: Text("Narrator Personality", style: AppTheme.textTheme.bodyLarge),
            subtitle: Text(_isMaleVoice ? "Authoritative (Masculine)" : "Natural (Feminine)", style: AppTheme.textTheme.bodyMedium),
            trailing: Switch(
              value: _isMaleVoice,
              onChanged: (value) async {
                setState(() => _isMaleVoice = value);
                try {
                  await ref.read(audioHandlerProvider).setVoiceGender(value);
                  // Refresh rate/pitch labels if needed
                  if (value) {
                    _speechPitch = 0.6;
                  } else {
                    _speechPitch = 1.0;
                  }
                } catch (_) {}
              },
              activeThumbColor: theme.colorScheme.primary,
            ),
          ),

          const SizedBox(height: 8),

          // Quick presets
          ListTile(
            title: Text("Voice Presets", style: AppTheme.textTheme.bodyLarge),
            subtitle: Text("Quick voice configurations", style: AppTheme.textTheme.bodyMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildPresetChip("Calm Reader", 0.35, 0.9),
                _buildPresetChip("Default", 0.45, 1.0),
                _buildPresetChip("Brisk", 0.6, 1.0),
                _buildPresetChip("Fast Brief", 0.8, 1.1),
                _buildPresetChip("Deep Voice", 0.45, 0.7),
                _buildPresetChip("High Tone", 0.45, 1.5),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          ListTile(
            title: Text("Background Playback", style: AppTheme.textTheme.bodyLarge),
            subtitle: Text("Enable news broadcast in notification tray", style: AppTheme.textTheme.bodyMedium),
            trailing: const Icon(Icons.check_circle, color: Colors.green),
          ),
          
          const SizedBox(height: 32),
          _buildSectionHeader("Data & Dispatch"),
          const VintageDivider(thickness: 1.0, spacing: 8.0),
          ListTile(
            title: Text("Clear Local Archives", style: AppTheme.textTheme.bodyLarge),
            subtitle: Text("Permanently delete cached daily editions", style: AppTheme.textTheme.bodyMedium),
            leading: const Icon(Icons.delete_outline),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('editionId');
              await prefs.remove('editionArticles');
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Archives Cleared")),
              );
            },
          ),
          
          const SizedBox(height: 32),
          _buildSectionHeader("About System"),
          const VintageDivider(thickness: 1.0, spacing: 8.0),
          ListTile(
            title: Text("System Information", style: AppTheme.textTheme.bodyLarge),
            subtitle: Text("Sannicle News App v1.0.4 - Production", style: AppTheme.textTheme.bodyMedium),
            leading: const Icon(Icons.info_outline),
            onTap: () => context.push('/about'),
          ),
          
          const SizedBox(height: 64),
          const Center(
            child: Text(
              "PROPRIETARY BROADCAST SYSTEM",
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 2.0,
                fontWeight: FontWeight.w300,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTheme.textTheme.headlineMedium?.copyWith(
        fontSize: 20,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildPresetChip(String label, double rate, double pitch) {
    final theme = Theme.of(context);
    return ActionChip(
      label: Text(label, style: TextStyle(
        fontSize: 12,
        color: theme.colorScheme.onSurface,
        fontFamily: AppTheme.bodyFont,
      )),
      backgroundColor: theme.colorScheme.surface,
      side: BorderSide(color: theme.dividerTheme.color ?? AppTheme.borders),
      onPressed: () {
        _saveRate(rate);
        _savePitch(pitch);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Voice preset "$label" applied')),
        );
      },
    );
  }

  String _speedLabel(double rate) {
    if (rate <= 0.3) return 'Very Slow — thoughtful pace';
    if (rate <= 0.45) return 'Normal — measured cadence';
    if (rate <= 0.6) return 'Brisk — efficient delivery';
    if (rate <= 0.8) return 'Fast — rapid briefing';
    return 'Very Fast — speed reading';
  }

  String _pitchLabel(double pitch) {
    if (pitch <= 0.7) return 'Deep — authoritative bass tone';
    if (pitch <= 1.0) return 'Normal — natural speaking voice';
    if (pitch <= 1.3) return 'Elevated — clear and bright';
    return 'High — emphatic tone';
  }
}
