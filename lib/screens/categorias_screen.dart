import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CategoriasScreen extends StatelessWidget {
  const CategoriasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Usamos el fondo del tema automáticamente
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('categorias').snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.only(top: 10, bottom: 80),
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                // El estilo ya está predefinido en main.dart
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF1F8E9),
                    child: Icon(Icons.label, color: Color(0xFF6B8E23)),
                  ),
                  title: Text(
                    data['nombre'] ?? 'Sin nombre',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Color(0xFF556B2F),
                    ),
                  ),
                  subtitle: Text(
                    data['descripcion'] ?? '🏷️ Descripción pendiente',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_note, color: Colors.blue),
                        onPressed: () => _dialogo(context, doc: doc),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_sweep_outlined,
                          color: Colors.red,
                        ),
                        onPressed: () => doc.reference.delete(),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFF48FB1), // Rosa fuerte
        onPressed: () => _dialogo(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _dialogo(BuildContext context, {DocumentSnapshot? doc}) {
    final data = doc?.data() as Map<String, dynamic>?;

    final nombreCtrl = TextEditingController(text: data?['nombre'] ?? '');
    final descCtrl = TextEditingController(text: data?['descripcion'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(doc == null ? '➕ Nueva Categoría' : '✏️ Editar Categoría'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre (Ej. Tropicales)',
                prefixIcon: Icon(Icons.edit),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Descripción 🏷️'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            // Estilo por defecto rosa
            onPressed: () {
              if (nombreCtrl.text.isEmpty) return; // Validación básica
              final nuevosDatos = {
                'nombre': nombreCtrl.text,
                'descripcion': descCtrl.text,
              };

              if (doc == null) {
                FirebaseFirestore.instance
                    .collection('categorias')
                    .add(nuevosDatos);
              } else {
                doc.reference.update(nuevosDatos);
              }
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
