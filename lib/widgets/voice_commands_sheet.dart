import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:salon_app/view/calender_view.dart';
import 'package:salon_app/view/client_view.dart';
import 'package:salon_app/view/setting_scrreen.dart';
import 'package:salon_app/view/revenue_view.dart';
import 'package:salon_app/view/shop_screen.dart';
import 'package:salon_app/controller/shop_controller.dart';

class VoiceCommandsSheet extends StatefulWidget {
  const VoiceCommandsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const VoiceCommandsSheet(),
    );
  }

  @override
  State<VoiceCommandsSheet> createState() => _VoiceCommandsSheetState();
}

class _VoiceCommandsSheetState extends State<VoiceCommandsSheet> with SingleTickerProviderStateMixin {
  late stt.SpeechToText _speech;
  bool _isAvailable = false;
  bool _isListening = false;
  String _spokenText = '';
  String _statusMessage = 'Tap to speak';
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  Future<void> _initSpeech() async {
    try {
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        if (mounted) {
          setState(() {
            _isAvailable = false;
            _statusMessage = 'Microphone permission denied. Tap a suggestion!';
          });
        }
        return;
      }

      _isAvailable = await _speech.initialize(
        onStatus: (status) {
          if (mounted) {
            if (status == 'done' || status == 'notListening') {
              setState(() {
                _isListening = false;
                _pulseController.stop();
                if (_spokenText.isEmpty) {
                  _statusMessage = 'Tap to speak';
                }
              });
            }
          }
        },
        onError: (errorNotification) {
          if (mounted) {
            setState(() {
              _isListening = false;
              _pulseController.stop();
              _statusMessage = 'Listening failed. Try tapping a suggestion below!';
            });
          }
        },
      );
    } catch (_) {
      _isAvailable = false;
    }
  }

  void _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) {
        setState(() {
          _isListening = false;
          _pulseController.stop();
          _statusMessage = 'Tap to speak';
        });
      }
    } else {
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        if (mounted) {
          setState(() {
            _statusMessage = 'Microphone permission required!';
          });
        }
        return;
      }

      if (!_isAvailable) {
        await _initSpeech();
      }

      if (!mounted) return;
      if (_isAvailable) {
        setState(() {
          _isListening = true;
          _spokenText = '';
          _statusMessage = 'Listening...';
        });
        _pulseController.repeat(reverse: true);

        await _speech.listen(
          listenFor: const Duration(seconds: 10),
          pauseFor: const Duration(seconds: 3),
          onResult: (result) {
            if (mounted) {
              setState(() {
                _spokenText = result.recognizedWords;
                if (_spokenText.isNotEmpty) {
                  _statusMessage = '"$_spokenText"';
                }
              });

              if (result.finalResult && _spokenText.isNotEmpty) {
                _handleVoiceCommand(_spokenText);
              }
            }
          },
        );
      } else {
        setState(() {
          _isListening = true;
          _statusMessage = 'Listening...';
        });
        _pulseController.repeat(reverse: true);

        Future.delayed(const Duration(seconds: 3), () {
          if (mounted && _isListening) {
            setState(() {
              _isListening = false;
              _pulseController.stop();
              _statusMessage = 'Speech unavailable on this device. Tap a suggestion!';
            });
          }
        });
      }
    }
  }

  void _handleVoiceCommand(String text) {
    final lower = text.toLowerCase();
    Navigator.pop(context); // close modal

    if (lower.contains('booking') || lower.contains('calendar') || lower.contains('appointment')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CalendarView(initialSelectedIndex: 1)),
      );
    } else if (lower.contains('billing') || lower.contains('invoice') || lower.contains('payment')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const RevenueView(initialSelectedIndex: 5)),
      );
    } else if (lower.contains('client') || lower.contains('customer')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ClientsView(initialSelectedIndex: 2)),
      );
    } else if (lower.contains('setting') || lower.contains('profile')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SettingsScreen()),
      );
    } else if (lower.contains('revenue') || lower.contains('income') || lower.contains('earning')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const RevenueView(initialSelectedIndex: 5)),
      );
    } else if (lower.contains('shop') || lower.contains('product')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => ShopController(),
            child: const ShopScreen(),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Command not recognized: "$text"'),
          backgroundColor: const Color(0xFF9333EA),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFE9D5FF), // Matching screenshot soft purple background
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header Row ──────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Text('🎤', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Voice Commands',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E1065),
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.white70,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 18, color: Color(0xFF4C1D95)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // ── Center Mic Glowing Button ────────────────────────────────────
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final scale = _isListening ? 1.0 + (_pulseController.value * 0.15) : 1.0;
              final shadowRadius = _isListening ? 20.0 + (_pulseController.value * 25.0) : 12.0;

              return Transform.scale(
                scale: scale,
                child: GestureDetector(
                  onTap: _toggleListening,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFD946EF), Color(0xFFA855F7), Color(0xFF8B5CF6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD946EF).withOpacity(_isListening ? 0.6 : 0.3),
                          blurRadius: shadowRadius,
                          spreadRadius: _isListening ? 6 : 2,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.mic_rounded,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 18),

          // ── Status / Spoken Text ──────────────────────────────────────────
          Text(
            _statusMessage,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: _isListening ? FontWeight.bold : FontWeight.w500,
              color: const Color(0xFF4C1D95),
            ),
          ),

          const SizedBox(height: 28),

          // ── SUGGESTIONS Section ──────────────────────────────────────────
          Text(
            'SUGGESTIONS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: const Color(0xFF6B21A8).withOpacity(0.7),
            ),
          ),

          const SizedBox(height: 14),

          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildSuggestionChip('Show today\'s bookings', () => _handleVoiceCommand('Show today\'s bookings')),
              _buildSuggestionChip('Open billing', () => _handleVoiceCommand('Open billing')),
              _buildSuggestionChip('Show all clients', () => _handleVoiceCommand('Show all clients')),
              _buildSuggestionChip('Open settings', () => _handleVoiceCommand('Open settings')),
              _buildSuggestionChip('Show today\'s revenue', () => _handleVoiceCommand('Show today\'s revenue')),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F3FF), // Pill white-lavender background matching screenshot
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF3B0764),
          ),
        ),
      ),
    );
  }
}
