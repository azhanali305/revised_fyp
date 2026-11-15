// Place this file at: lib/screens/patient/patient_registration_page.dart
//
// Dual-purpose per the updated flow: Add Patient AND Edit Patient, both
// launched from the caregiver's Patient List screen.
//  - Add mode (existingPatient == null): creates a new Firestore doc +
//    local profile cache, and sets it as this device's active patient.
//  - Edit mode (existingPatient != null): form pre-filled, updates the
//    same Firestore doc + local profile cache, keeps the original
//    patientId/createdAt.
// Either way it pops back to the Patient List with `true` on success.
//
// Input restrictions (mirrors caregiver_registration_page.dart): name and
// relationship fields only accept letters/spaces, emergency contact phone
// only accepts digits and a leading '+'.
//
// Language preference: on successful save, the patient's chosen
// "Preferred Language" is also applied as the app-wide LangPreference
// (live update + persisted), since this is the screen where that
// preference is first captured.
//
// Language display: field labels, dropdown items, and the submit button
// are bilingual. Typed-in values and validation error messages are kept
// English-only — same reasoning as caregiver_registration_page.dart
// (errors render in the tightest space in the form, right under the
// field). This screen runs before LangPreference may have been set yet
// (fresh add), so it renders with the English-primary default sizing
// until the caregiver picks "Urdu" from the dropdown and saves.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyp_revised/models/patient_model.dart';
import 'package:fyp_revised/services/patient_data_service.dart';
import 'package:fyp_revised/core/lang_text_scale.dart';
import 'package:fyp_revised/core/lang_preference_repository.dart';

class PatientRegistrationPage extends StatefulWidget {
  final String caregiverId;
  final PatientModel? existingPatient;

  const PatientRegistrationPage({
    super.key,
    required this.caregiverId,
    this.existingPatient,
  });

  bool get isEditing => existingPatient != null;

  @override
  State<PatientRegistrationPage> createState() =>
      _PatientRegistrationPageState();
}

class _PatientRegistrationPageState extends State<PatientRegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _relationshipController =
      TextEditingController();
  final TextEditingController _emergencyNameController =
      TextEditingController();
  final TextEditingController _emergencyPhoneController =
      TextEditingController();

  DateTime? _selectedDate;
  String _selectedGender = "Male";
  String _selectedLanguage = "English";
  bool _isSubmitting = false;

  static final _lettersOnly = RegExp(r'[a-zA-Z ]');
  static final _lettersOnlyFull = RegExp(r'^[a-zA-Z ]+$');
  static final _phoneChars = RegExp(r'[0-9+]');
  static final _phoneFull = RegExp(r'^\+?[0-9]+$');

  @override
  void initState() {
    super.initState();
    final existing = widget.existingPatient;
    if (existing != null) {
      _nameController.text = existing.fullName;
      _selectedDate = existing.dateOfBirth;
      _dobController.text =
          "${existing.dateOfBirth.day}/${existing.dateOfBirth.month}/${existing.dateOfBirth.year}";
      _selectedGender = existing.gender;
      _relationshipController.text = existing.relationshipWithCaregiver;
      _selectedLanguage = existing.preferredLanguage;
      _emergencyNameController.text = existing.emergencyContactName;
      _emergencyPhoneController.text = existing.emergencyContactPhone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _relationshipController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(1950),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      _selectedDate = picked;
      _dobController.text = "${picked.day}/${picked.month}/${picked.year}";
      setState(() {});
    }
  }

  // Applies the patient's chosen language app-wide: updates the live
  // LangPreference notifier and persists it for future launches.
  Future<void> _onPatientRegistrationComplete(AppLang selectedLang) async {
    // 1. Update the live app state immediately
    LangPreferenceScope.of(context).setLang(selectedLang);
    // 2. Persist it so it survives app restarts
    await LangPreferenceRepository.save(selectedLang);
  }

  Future<void> _savePatient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final isEditing = widget.isEditing;
      final patientId = isEditing
          ? widget.existingPatient!.patientId
          : FirebaseFirestore.instance.collection('patients').doc().id;

      final patient = PatientModel(
        patientId: patientId,
        caregiverId: widget.caregiverId,
        fullName: _nameController.text.trim(),
        dateOfBirth: _selectedDate!,
        gender: _selectedGender,
        relationshipWithCaregiver: _relationshipController.text.trim(),
        preferredLanguage: _selectedLanguage,
        emergencyContactName: _emergencyNameController.text.trim(),
        emergencyContactPhone: _emergencyPhoneController.text.trim(),
        createdAt: isEditing ? widget.existingPatient!.createdAt : DateTime.now(),
      );

      // Source of truth in Firestore.
      await FirebaseFirestore.instance
          .collection('patients')
          .doc(patientId)
          .set(patient.toMap());

      // Local cache, per patientId.
      await PatientDataService.savePatientProfile(patient);

      if (!isEditing) {
        // A newly added patient becomes this device's active patient by
        // default; the caregiver can switch via the Patient List.
        await PatientDataService.setActivePatient(patientId);
      }

      // Apply the patient's preferred language app-wide now that the
      // patient record has been saved successfully.
      if (mounted) {
        final selectedAppLang =
            _selectedLanguage == "Urdu" ? AppLang.ur : AppLang.en;
        await _onPatientRegistrationComplete(selectedAppLang);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not save patient: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BilingualLine(
          widget.isEditing ? "Edit Patient" : "Add Patient",
          widget.isEditing ? "مریض میں ترمیم کریں" : "مریض شامل کریں",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  inputFormatters: [FilteringTextInputFormatter.allow(_lettersOnly)],
                  decoration: InputDecoration(
                    label: const BilingualLine("Patient Full Name", "مریض کا پورا نام"),
                    prefixIcon: const Icon(Icons.person),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Enter patient's name";
                    }
                    if (!_lettersOnlyFull.hasMatch(value)) {
                      return "Name can only contain letters";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _dobController,
                  readOnly: true,
                  onTap: _selectDate,
                  decoration: InputDecoration(
                    label: const BilingualLine("Date of Birth", "تاریخ پیدائش"),
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (_selectedDate == null) {
                      return "Select Date of Birth";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  decoration: InputDecoration(
                    label: const BilingualLine("Gender", "جنس"),
                    prefixIcon: const Icon(Icons.wc),
                    border: const OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: "Male",
                      child: BilingualLine("Male", "مرد"),
                    ),
                    DropdownMenuItem(
                      value: "Female",
                      child: BilingualLine("Female", "عورت"),
                    ),
                    DropdownMenuItem(
                      value: "Other",
                      child: BilingualLine("Other", "دیگر"),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedGender = value ?? "Male";
                    });
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _relationshipController,
                  inputFormatters: [FilteringTextInputFormatter.allow(_lettersOnly)],
                  decoration: InputDecoration(
                    label: const BilingualLine("Relationship with Caregiver", "نگہداشت کنندہ سے رشتہ",
                        wrap: true, maxLines: 2),
                    hintText: "e.g. Son, Daughter, Spouse",
                    prefixIcon: const Icon(Icons.family_restroom),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Enter the relationship";
                    }
                    if (!_lettersOnlyFull.hasMatch(value)) {
                      return "Relationship can only contain letters";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: _selectedLanguage,
                  decoration: InputDecoration(
                    label: const BilingualLine("Preferred Language", "ترجیحی زبان"),
                    prefixIcon: const Icon(Icons.language),
                    border: const OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: "English",
                      child: BilingualLine("English", "انگریزی"),
                    ),
                    DropdownMenuItem(
                      value: "Urdu",
                      child: BilingualLine("Urdu", "اردو"),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedLanguage = value ?? "English";
                    });
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _emergencyNameController,
                  inputFormatters: [FilteringTextInputFormatter.allow(_lettersOnly)],
                  decoration: InputDecoration(
                    label: const BilingualLine("Emergency Contact Name", "ہنگامی رابطے کا نام",
                        wrap: true, maxLines: 2),
                    prefixIcon: const Icon(Icons.contact_emergency),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Enter an emergency contact name";
                    }
                    if (!_lettersOnlyFull.hasMatch(value)) {
                      return "Name can only contain letters";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _emergencyPhoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.allow(_phoneChars)],
                  decoration: InputDecoration(
                    label: const BilingualLine("Emergency Contact Phone", "ہنگامی رابطے کا فون",
                        wrap: true, maxLines: 2),
                    prefixIcon: const Icon(Icons.phone_in_talk),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Enter an emergency contact phone number";
                    }
                    if (!_phoneFull.hasMatch(value)) {
                      return "Phone can only contain numbers and a leading +";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _savePatient,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : BilingualLine(
                            widget.isEditing ? "Update Patient" : "Save Patient",
                            widget.isEditing ? "مریض کو اپ ڈیٹ کریں" : "مریض کو محفوظ کریں",
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
