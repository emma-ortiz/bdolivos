import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FrutasScreen extends StatelessWidget {
  const FrutasScreen({super.key});

  // Función para obtener el emoji según el nombre
  String _obtenerEmojiInteligente(String nombreFruta) {
    final nombre = nombreFruta.toLowerCase().trim();
    final diccionario = {
      'mango': '🥭',
      'manzana': '🍎',
      'fresa': '🍓',
      'piña': '🍍',
      'pina': '🍍',
      'platano': '🍌',
      'plátano': '🍌',
      'sandia': '🍉',
      'sandía': '🍉',
      'kiwi': '🥝',
      'naranja': '🍊',
      'uva': '🍇',
      'durazno': '🍑',
      'pera': '🍐',
      'limon': '🍋',
      'limón': '🍋',
      'aguacate': '🥑',
      'coco': '🥥',
      'melon': '🍈',
    };

    // Busca coincidencia parcial
    for (var entrada in diccionario.entries) {
      if (nombre.contains(entrada.key)) return entrada.value;
    }
    return '🌿';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(
        // R: READ (Leer datos en tiempo real)
        stream: FirebaseFirestore.instance.collection('frutas').snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.only(top: 10, bottom: 80),
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final nombre = data['nombre'] ?? 'Sin nombre';

              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFF1F8E9),
                    radius: 25,
                    child: Text(
                      _obtenerEmojiInteligente(nombre),
                      style: const TextStyle(fontSize: 25),
                    ),
                  ),
                  title: Text(
                    nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF556B2F),
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['descripcion'] ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Etiqueta de precio y categoría
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF48FB1).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              '\$${data['precio']}',
                              style: const TextStyle(
                                color: Color(0xFF556B2F),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '🏷️ ${data['categoria']}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // BOTONES DE EDITAR Y BORRAR (U y D del CRUD)
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // U: UPDATE (Actualizar)
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blue,
                              size: 22,
                            ),
                            onPressed: () =>
                                _abrirFormulario(context, doc: doc),
                          ),
                          // D: DELETE (Borrar)
                          IconButton(
                            icon: const Icon(
                              Icons.delete_forever,
                              color: Colors.redAccent,
                              size: 22,
                            ),
                            onPressed: () => _confirmarBorrado(context, doc),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
      // C: CREATE (Crear)
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFF48FB1),
        onPressed: () => _abrirFormulario(context),
        child: const Icon(Icons.add_shopping_cart, color: Colors.white),
      ),
    );
  }

  // DIÁLOGO PARA CREAR Y EDITAR
  void _abrirFormulario(BuildContext context, {DocumentSnapshot? doc}) {
    final data = doc?.data() as Map<String, dynamic>?;

    final nombreCtrl = TextEditingController(text: data?['nombre'] ?? '');
    final descCtrl = TextEditingController(text: data?['descripcion'] ?? '');
    final precioCtrl = TextEditingController(
      text: data?['precio']?.toString() ?? '',
    );
    String? catSeleccionada = data?['categoria'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(doc == null ? '➕ Nueva Fruta' : '✏️ Editar Fruta'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: precioCtrl,
                  decoration: const InputDecoration(labelText: 'Precio'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 15),
                // Selector de Categoría
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('categorias')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const LinearProgressIndicator();
                    }
                    var cats = snapshot.data!.docs
                        .map((c) => c['nombre'].toString())
                        .toList();
                    return DropdownButtonFormField<String>(
                      initialValue:
                          (catSeleccionada != null &&
                              cats.contains(catSeleccionada))
                          ? catSeleccionada
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Categoría 🏷️',
                      ),
                      items: cats
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setStateDialog(() => catSeleccionada = val),
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nombreCtrl.text.isEmpty || precioCtrl.text.isEmpty) return;
                final datos = {
                  'nombre': nombreCtrl.text,
                  'descripcion': descCtrl.text,
                  'precio': double.tryParse(precioCtrl.text) ?? 0.0,
                  'categoria': catSeleccionada ?? 'Sin categoría',
                };
                // Si doc es nulo, CREA. Si existe, ACTUALIZA.
                if (doc == null) {
                  FirebaseFirestore.instance.collection('frutas').add(datos);
                } else {
                  doc.reference.update(datos);
                }
                Navigator.pop(context);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  // DIÁLOGO DE CONFIRMACIÓN PARA BORRAR
  void _confirmarBorrado(BuildContext context, DocumentSnapshot doc) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar fruta? 🗑️'),
        content: Text(
          '¿Seguro que quieres quitar "${doc['nombre']}" del inventario?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No, esperar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              doc.reference.delete();
              Navigator.pop(context);
            },
            child: const Text(
              'Sí, borrar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
