import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../database/database_helper.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  
  String _priority = 'medium';
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  bool _isCompleted = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController = TextEditingController(text: widget.task?.description ?? '');
    
    if (widget.task != null) {
      _priority = widget.task!.priority;
      _dueDate = widget.task!.dueDate;
      if (widget.task!.dueDate != null) {
        _dueTime = TimeOfDay(
          hour: widget.task!.dueDate!.hour,
          minute: widget.task!.dueDate!.minute,
        );
      }
      _isCompleted = widget.task!.isCompleted;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Combinar fecha y hora si ambos están definidos
    DateTime? finalDueDate;
    if (_dueDate != null) {
      if (_dueTime != null) {
        finalDueDate = DateTime(
          _dueDate!.year,
          _dueDate!.month,
          _dueDate!.day,
          _dueTime!.hour,
          _dueTime!.minute,
        );
      } else {
        // Si solo hay fecha, usar 23:59 por defecto
        finalDueDate = DateTime(
          _dueDate!.year,
          _dueDate!.month,
          _dueDate!.day,
          23,
          59,
        );
      }
    }

    final task = Task(
      id: widget.task?.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _priority,
      dueDate: finalDueDate,
      isCompleted: _isCompleted,
      createdAt: widget.task?.createdAt ?? DateTime.now(),
    );

    if (widget.task == null) {
      await DatabaseHelper.instance.create(task);
    } else {
      await DatabaseHelper.instance.update(task);
    }

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.task == null ? 'Tarea creada' : 'Tarea actualizada'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.pop(context, true);
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFFFD700),
              onPrimary: Colors.black,
              surface: Color(0xFF1f1f1f),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _dueDate) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _dueTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFFFD700),
              onPrimary: Colors.black,
              surface: Color(0xFF1f1f1f),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _dueTime) {
      setState(() {
        _dueTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0a0a0a),
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFF1a1a1a),
                Color(0xFF2d2d2d),
              ],
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFFFD700)),
          onPressed: () => Navigator.pop(context),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              Color(0xFFFFD700),
              Color(0xFFFFAF00),
            ],
          ).createShader(bounds),
          child: Text(
            widget.task == null ? 'Nueva Tarea' : 'Editar Tarea',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title field
                      _buildSectionLabel('Título'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleController,
                        style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Ingrese el título de la tarea',
                          hintStyle: GoogleFonts.poppins(color: Colors.grey.shade600),
                          filled: true,
                          fillColor: const Color(0xFF1f1f1f),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0x30FFD700)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Por favor ingrese un título';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Description field
                      _buildSectionLabel('Descripción'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descriptionController,
                        style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Ingrese la descripción',
                          hintStyle: GoogleFonts.poppins(color: Colors.grey.shade600),
                          filled: true,
                          fillColor: const Color(0xFF1f1f1f),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0x30FFD700)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Por favor ingrese una descripción';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Priority selector
                      _buildSectionLabel('Prioridad'),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1f1f1f),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0x30FFD700)),
                        ),
                        child: Column(
                          children: [
                            _buildPriorityOption('high', 'Alta', Icons.arrow_upward, const Color(0xFFFF6B6B)),
                            Divider(height: 1, color: Colors.grey.shade800),
                            _buildPriorityOption('medium', 'Media', Icons.remove, const Color(0xFFFFD700)),
                            Divider(height: 1, color: Colors.grey.shade800),
                            _buildPriorityOption('low', 'Baja', Icons.arrow_downward, const Color(0xFF4ECDC4)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Due date selector
                      _buildSectionLabel('Fecha de vencimiento (opcional)'),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _selectDate,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1f1f1f),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0x30FFD700)),
                          ),
                          child: Row(
                            children: [
                              ShaderMask(
                                shaderCallback: (bounds) => const LinearGradient(
                                  colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                                ).createShader(bounds),
                                child: const Icon(Icons.calendar_today, color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _dueDate == null
                                    ? 'Seleccionar fecha'
                                    : DateFormat('dd MMM yyyy', 'es').format(_dueDate!),
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: _dueDate == null ? Colors.grey.shade600 : const Color(0xFFFFD700),
                                ),
                              ),
                              const Spacer(),
                              if (_dueDate != null)
                                IconButton(
                                  icon: const Icon(Icons.clear, size: 20),
                                  onPressed: () {
                                    setState(() {
                                      _dueDate = null;
                                    });
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Time selector
                      _buildSectionLabel('Hora de vencimiento (opcional)'),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _dueDate != null ? _selectTime : null,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1f1f1f),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _dueDate != null 
                                ? const Color(0x30FFD700) 
                                : const Color(0x10FFD700),
                            ),
                          ),
                          child: Row(
                            children: [
                              ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: _dueDate != null
                                    ? [const Color(0xFFFFD700), const Color(0xFFFF8C00)]
                                    : [Colors.grey.shade700, Colors.grey.shade600],
                                ).createShader(bounds),
                                child: const Icon(Icons.access_time, color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _dueTime == null
                                    ? (_dueDate != null ? 'Seleccionar hora' : 'Primero selecciona una fecha')
                                    : _dueTime!.format(context),
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: _dueTime == null 
                                    ? Colors.grey.shade600 
                                    : const Color(0xFFFFD700),
                                  fontWeight: _dueTime != null ? FontWeight.w600 : FontWeight.w400,
                                ),
                              ),
                              const Spacer(),
                              if (_dueTime != null)
                                IconButton(
                                  icon: const Icon(Icons.clear, size: 20),
                                  color: Colors.grey.shade600,
                                  onPressed: () {
                                    setState(() {
                                      _dueTime = null;
                                    });
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Completed checkbox
                      if (widget.task != null)
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF1f1f1f),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0x30FFD700)),
                          ),
                          child: CheckboxListTile(
                            title: Text(
                              'Tarea completada',
                              style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                            ),
                            value: _isCompleted,
                            onChanged: (value) {
                              setState(() {
                                _isCompleted = value ?? false;
                              });
                            },
                            activeColor: const Color(0xFF4ECDC4),
                            checkColor: Colors.black,
                          ),
                        ),
                      const SizedBox(height: 32),

                      // Save button
                      Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Color(0xFFFFD700),
                              Color(0xFFFFAF00),
                              Color(0xFFFF8C00),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x66FFD700),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _saveTask,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            widget.task == null ? 'Crear Tarea' : 'Guardar Cambios',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                              letterSpacing: 1,
                            ),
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

  Widget _buildSectionLabel(String text) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Color(0xFFFFD700), Color(0xFFFFAF00)],
      ).createShader(bounds),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildPriorityOption(String value, String label, IconData icon, Color color) {
    final isSelected = _priority == value;
    
    return InkWell(
      onTap: () {
        setState(() {
          _priority = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    color.withOpacity(0.3),
                    color.withOpacity(0.1),
                  ],
                )
              : null,
          borderRadius: value == 'high'
              ? const BorderRadius.vertical(top: Radius.circular(12))
              : value == 'low'
                  ? const BorderRadius.vertical(bottom: Radius.circular(12))
                  : BorderRadius.zero,
          border: isSelected
              ? Border.all(color: color.withOpacity(0.5), width: 2)
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected ? color : Colors.grey.shade400,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(Icons.check_circle, color: color, size: 24)
            else
              Icon(Icons.radio_button_unchecked, color: Colors.grey.shade700, size: 24),
          ],
        ),
      ),
    );
  }
}
