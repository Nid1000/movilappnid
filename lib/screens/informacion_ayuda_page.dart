import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/delicias_appbar.dart';
import '../widgets/delicias_card.dart';
import '../models/informacion_ayuda.dart';

class InformacionAyudaPage extends StatefulWidget {
  const InformacionAyudaPage({super.key});

  @override
  _InformacionAyudaPageState createState() => _InformacionAyudaPageState();
}

class _InformacionAyudaPageState extends State<InformacionAyudaPage> {
  List<Map<String, String>> data = [];

  final List<InformacionAyuda> items = [
    InformacionAyuda(
      titulo: '¿Como hacer pedidos en la web?',
      detalles: [
        {'Paso': '1', 'Descripción': 'Ir al sitio web y seleccionar productos.'},
        {'Paso': '2', 'Descripción': 'Añadir productos al carrito.'},
        {'Paso': '3', 'Descripción': 'Realizar el pago con tarjeta.'},
      ],
    ),
    InformacionAyuda(
      titulo: 'Hora de atención',
      detalles: [
        {'Día': 'Lunes a Viernes', 'Hora': '9:00 AM - 6:00 PM'},
        {'Sábado': '8:00 AM - 2:00 PM'},
        {'Domingo': 'Cerrado'},
      ],
    ),
    InformacionAyuda(
      titulo: 'Pago con tarjeta',
      detalles: [
        {'Método': 'Visa', 'Descripción': 'Pago seguro con tarjeta Visa.'},
        {'Método': 'Mastercard', 'Descripción': 'Pago seguro con tarjeta Mastercard.'},
      ],
    ),
    InformacionAyuda(
      titulo: 'Politica de devoluciones',
      detalles: [
        {'Condición': 'Producto en mal estado', 'Acción': 'Reemplazo o devolución del dinero.'},
        {'Condición': 'Producto no usado', 'Acción': 'Devolución en 15 días.'},
      ],
    ),
    InformacionAyuda(
      titulo: 'Ubicación y contacto',
      detalles: [
        {'Dirección': 'Jr. Parra del riego', 'Teléfono': '+51 234 567 890'},
        {'Email': 'delicias@empresa.com', 'Sitio Web': 'www.empresa.com'},
      ],
    ),
  ];

  void _openDialog(String title) {
    final selectedItem = items.firstWhere((item) => item.titulo == title);

    setState(() {
      data = selectedItem.detalles;
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Clave')),
              DataColumn(label: Text('Detalle')),
            ],
            rows: data.map((e) {
              return DataRow(
                cells: [
                  DataCell(Text(e.keys.first)),
                  DataCell(Text(e.values.first)),
                ],
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DeliciasAppBar(title: 'Información / Ayuda'),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(18),
          itemBuilder: (_, i) => _buildCard(items[i].titulo), 
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemCount: items.length,
        ),
      ),
    );
  }

  Widget _buildCard(String title) {
    return DeliciasCard(
      onTap: () => _openDialog(title), 
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.text),
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppColors.text),
        ],
      ),
    );
  }
}