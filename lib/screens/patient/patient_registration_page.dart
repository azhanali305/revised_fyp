import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyp_revised/models/patient_model.dart';
import 'package:fyp_revised/services/patient_data_service.dart';
import 'package:fyp_revised/core/lang_text_scale.dart';
import 'package:fyp_revised/core/lang_preference_repository.dart';
import 'package:fyp_revised/l10n/app_localizations.dart';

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


  Future<void> _onPatientRegistrationComplete(AppLang selectedLang) async {
    LangPreferenceScope.of(context).setLang(selectedLang);
    await LangPreferenceRepository.save(selectedLang);
  }

  Future<void> _savePatient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final l10n = AppLocalizations.of(context)!;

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

      await FirebaseFirestore.instance
          .collection('patients')
          .doc(patientId)
          .set(patient.toMap());


      await PatientDataService.savePatientProfile(patient);

      if (!isEditing) {
        await PatientDataService.setActivePatient(patientId);
      }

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
          SnackBar(content: Text(l10n.couldSavePatient(e.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? l10n.editPatient : l10n.addPatient,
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
                    label: Text(l10n.patientFullName),
                    prefixIcon: const Icon(Icons.person),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.enterPatientsNameValidator;
                    }
                    if (!_lettersOnlyFull.hasMatch(value)) {
                      return l10n.nameOnlyContainLetters;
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
                    label: Text(l10n.dateBirth),
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (_selectedDate == null) {
                      return l10n.selectDateBirth;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  decoration: InputDecoration(
                    label: Text(l10n.gender),
                    prefixIcon: const Icon(Icons.wc),
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: "Male",
                      child: Text(l10n.male),
                    ),
                    DropdownMenuItem(
                      value: "Female",
                      child: Text(l10n.female),
                    ),
                    DropdownMenuItem(
                      value: "Other",
                      child: Text(l10n.other),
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
                    label: Text(l10n.relationshipCaregiver, maxLines: 2),
                    hintText: l10n.eGSonDaughterSpouse,
                    prefixIcon: const Icon(Icons.family_restroom),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.enterRelationship;
                    }
                    if (!_lettersOnlyFull.hasMatch(value)) {
                      return l10n.relationshipOnlyContainLetters;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: _selectedLanguage,
                  decoration: InputDecoration(
                    label: Text(l10n.preferredLanguage),
                    prefixIcon: const Icon(Icons.language),
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: "English",
                      child: Text(l10n.english),
                    ),
                    DropdownMenuItem(
                      value: "Urdu",
                      child: Text(l10n.urdu),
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
                    label: Text(l10n.emergencyContactName, maxLines: 2),
                    prefixIcon: const Icon(Icons.contact_emergency),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.enterEmergencyContactName;
                    }
                    if (!_lettersOnlyFull.hasMatch(value)) {
                      return l10n.nameOnlyContainLetters;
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
                    label: Text(l10n.emergencyContactPhone, maxLines: 2),
                    prefixIcon: const Icon(Icons.phone_in_talk),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.enterEmergencyContactPhoneNumber;
                    }
                    if (!_phoneFull.hasMatch(value)) {
                      return l10n.phoneOnlyContainNumbersLeading;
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
                        : Text(
                            widget.isEditing ? l10n.updatePatient : l10n.savePatient,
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