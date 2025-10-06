import 'package:ai_project/ui/pdf/pdf_screen.dart';
import 'package:ai_project/utils/AppColor.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

String? selectedApi = 'gemini-2.0-flash';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingState();
}

class _SettingState extends State<Setting> {
  Color? selectedColor;
  void _pickColor({required Color color, required String colorName}) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Pick $colorName Color'),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: color,
              hexInputBar: true,
              onColorChanged: (Color colors) {
                // ❌ This only changes the local variable
                // ✅ Instead: Update `pickerColor` here
                setState(() {
                  selectedColor = colors;
                });
              },
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Done'),
              onPressed: () {
                // ✅ Apply selected color on "Done"
                if (colorName == "Primary") {
                  AppColor.customPrimaryColor = selectedColor!;
                  AppColor.customSecondaryColor =
                      selectedColor!.withValues(alpha: 0.3);
                  AppColor.customSecondaryColor1 =
                      selectedColor!.withValues(alpha: 0.1);
                }
                if (colorName == "Primary2") {
                  AppColor.customPrimaryColor2 = selectedColor!;
                }
                if (colorName == "Secondary") {
                  AppColor.customSecondaryColor = selectedColor!;
                }
                if (colorName == "Secondary2") {
                  AppColor.customSecondaryColor1 = selectedColor!;
                }
                setState(() {});
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Dropdown inside Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _buildDropdown<String>(
                  label: "Select Api",
                  selectedValue: selectedApi,
                  items: ['gemini-2.0-flash', 'gemma:2b'],
                  onChanged: (val) {
                    setState(() {
                      selectedApi = val;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Text(
                      'Tap any color to customize',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildColorPicker(
                          title: 'Primary',
                          color: AppColor.customPrimaryColor ??
                              AppColor.primaryColor,
                          onTap: () => _pickColor(
                            color: AppColor.customPrimaryColor ??
                                AppColor.primaryColor,
                            colorName: 'Primary',
                          ),
                        ),
                        _buildColorPicker(
                          title: 'Primary 2',
                          color: AppColor.customPrimaryColor2 ??
                              AppColor.primaryColor2,
                          onTap: () => _pickColor(
                            color: AppColor.customPrimaryColor2 ??
                                AppColor.primaryColor2,
                            colorName: 'Primary2',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildColorPicker(
                          title: 'Secondary',
                          color: AppColor.customSecondaryColor ??
                              AppColor.secondaryColor,
                          onTap: () => _pickColor(
                            color: AppColor.customSecondaryColor ??
                                AppColor.secondaryColor,
                            colorName: 'Secondary',
                          ),
                        ),
                        _buildColorPicker(
                          title: 'Secondary 2',
                          color: AppColor.customSecondaryColor1 ??
                              AppColor.secondaryColor1,
                          onTap: () => _pickColor(
                            color: AppColor.customSecondaryColor1 ??
                                AppColor.secondaryColor1,
                            colorName: 'Secondary2',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          AppColor.customPrimaryColor = null;
                          AppColor.customPrimaryColor2 = null;
                          AppColor.customSecondaryColor = null;
                          AppColor.customSecondaryColor1 = null;
                        });
                      },
                      icon: const Icon(
                        Icons.refresh,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Reset to Default',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(children: [
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => PdfRagPage()),
                      );
                    },
                    child: Text(
                      'Goto Pdf page',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  ),
                ]),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildColorPicker({
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: onTap,
          child: CircleAvatar(
            radius: 30,
            backgroundColor: color,
            child: const Icon(Icons.edit, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? selectedValue,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<T>(
          value: selectedValue,
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[100],
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
          icon: const Icon(Icons.arrow_drop_down),
          dropdownColor: Colors.white,
          items: items.map((T value) {
            return DropdownMenuItem<T>(
              value: value,
              child: Text(value.toString()),
            );
          }).toList(),
        ),
      ],
    );
  }
}
