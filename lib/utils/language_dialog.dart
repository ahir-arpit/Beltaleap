import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/language_controller.dart';

class LanguageOption {
  final String code;
  final String name;
  final String nativeName;
  final String flag;

  const LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flag,
  });
}

const List<LanguageOption> supportedLanguages = [
  LanguageOption(code: 'english', name: 'English', nativeName: 'English', flag: '🇬🇧'),
  LanguageOption(code: 'marathi', name: 'Marathi', nativeName: 'मराठी', flag: '🇮🇳'),
];

void showLanguageSelectionDialog(BuildContext context) {
  final langCtrl = context.read<LanguageController>();
  final currentLang = langCtrl.language;

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) {
      return Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.language_rounded, color: Color(0xFF752FED), size: 24),
                const SizedBox(width: 10),
                Text(
                  langCtrl.getText('Select Language', 'भाषा निवडा'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: supportedLanguages.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final lang = supportedLanguages[index];
                  final isSelected = lang.code == currentLang;

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3E8FF),
                        shape: BoxShape.circle,
                      ),
                      child: Text(lang.flag, style: const TextStyle(fontSize: 20)),
                    ),
                    title: Text(
                      lang.name,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? const Color(0xFF752FED) : const Color(0xFF1F2937),
                      ),
                    ),
                    subtitle: Text(
                      lang.nativeName,
                      style: TextStyle(
                        fontSize: 12,
                        color: isSelected ? const Color(0xFF752FED) : Colors.grey.shade600,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded, color: Color(0xFF752FED))
                        : null,
                    onTap: () {
                      Navigator.pop(ctx);
                      langCtrl.updateLanguage(lang.code);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            lang.code == 'marathi'
                                ? 'भाषा बदलली: ${lang.nativeName}'
                                : 'Language set to ${lang.name} (${lang.nativeName})',
                          ),
                          backgroundColor: const Color(0xFF752FED),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}
