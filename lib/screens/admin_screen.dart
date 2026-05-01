import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'categorias_screen.dart';
import 'frutas_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 👇 Aquí leemos quién es el usuario que acaba de entrar
    final usuario = FirebaseAuth.instance.currentUser;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('🛒 Olivos Verdes Admin'),
          backgroundColor: const Color(0xFF6B8E23),
          foregroundColor: Colors.white,
          elevation: 2,
          // Ya no necesitamos el botón de cerrar sesión aquí porque estará en el menú
          bottom: const TabBar(
            indicatorColor: Color(0xFFF48FB1),
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(
                icon: Icon(Icons.label_important_outline),
                text: 'Categorías 🏷️',
              ),
              Tab(icon: Icon(Icons.apple_outlined), text: 'Frutas 🍎'),
            ],
          ),
        ),

        // 👇 ESTE ES EL NUEVO MENÚ LATERAL DESPLEGABLE 👇
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Encabezado del menú con los datos del usuario
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  color: Color(0xFF6B8E23), // Fondo verde olivo
                ),
                accountName: const Text(
                  'Administrador Olivos Verdes 🌿',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                // Aquí mostramos el correo real de quien inició sesión
                accountEmail: Text(usuario?.email ?? 'Cargando correo...'),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Color(0xFFF1F8E9),
                  child: Icon(
                    Icons.storefront,
                    size: 40,
                    color: Color(0xFF556B2F),
                  ),
                ),
              ),

              // Botón de Cerrar Sesión en el menú
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text(
                  'Cerrar Sesión',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  FirebaseAuth.instance.signOut();
                },
              ),

              const Divider(),

              // Un pequeño detalle decorativo al final
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'App desarrollada para Olivos Verdes v1.0',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ),
        ),

        // -----------------------------------------------------
        body: const TabBarView(children: [CategoriasScreen(), FrutasScreen()]),
      ),
    );
  }
}
