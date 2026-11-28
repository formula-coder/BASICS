import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const BeloSinFronterasApp());
}

class BeloSinFronterasApp extends StatelessWidget {
  const BeloSinFronterasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Belo • Plata sin fronteras',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090B10),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.dark,
        ),
      ),
      home: const WalletShell(),
    );
  }
}

class ContactItem {
  final String id;
  final String name;
  final String belotag;
  final String country;
  final String flag;
  final bool isKnown;

  const ContactItem({
    required this.id,
    required this.name,
    required this.belotag,
    required this.country,
    required this.flag,
    required this.isKnown,
  });
}

class TxItem {
  final String icon;
  final String title;
  final String subtitle;
  final String amount;
  final bool isPositive;

  const TxItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.isPositive = false,
  });
}

class WalletShell extends StatefulWidget {
  const WalletShell({super.key});

  @override
  State<WalletShell> createState() => _WalletShellState();
}

class _WalletShellState extends State<WalletShell> {
  // Estado financiero del usuario
  double balanceUsdt = 640.50;
  double vaultUsdt = 120.00;
  bool hideBalance = false;
  bool beginnerMode = false;
  String selectedCurrency = 'COP';

  // Señales simuladas para el jurado
  bool activeCall = false;
  bool urgencyClipboard = false;
  bool erraticTyping = false;
  bool newLocation = false;
  int selectedContactIndex = 0;
  double prefilledAmount = 40.0;
  String prefilledMessage = '';

  final Map<String, double> fxRates = {
    'COP': 4180.0,
    'ARS': 1150.0,
    'BRL': 5.75,
  };

  final List<ContactItem> contacts = const [
    ContactItem(
      id: 'c1',
      name: 'Valentina Rojas',
      belotag: '@valen.rojas',
      country: 'Argentina (ARS)',
      flag: '🇦🇷',
      isKnown: true,
    ),
    ContactItem(
      id: 'c2',
      name: 'Soporte Oficial Premio',
      belotag: '@soporte.premio99',
      country: 'Brasil (Pix / BRL)',
      flag: '🇧🇷',
      isKnown: false,
    ),
    ContactItem(
      id: 'c3',
      name: 'Carlos Mendoza',
      belotag: '@carlos.mx',
      country: 'México (MXN)',
      flag: '🇲🇽',
      isKnown: false,
    ),
  ];

  final List<TxItem> transactions = [
    const TxItem(
      icon: '💸',
      title: 'Envío a @valen.rojas',
      subtitle: 'Hoy • Argentina (0% comisión)',
      amount: '-\$40.00 USDT',
    ),
    const TxItem(
      icon: '📷',
      title: 'Pago QR Pix • Café São Paulo',
      subtitle: 'Ayer • Brasil (Conversión auto)',
      amount: '-\$6.50 USDT',
    ),
    const TxItem(
      icon: '📈',
      title: 'Rendimiento Reserva USDT',
      subtitle: 'Hace 2 días • 10% APY',
      amount: '+\$0.35 USDT',
      isPositive: true,
    ),
  ];

  void _addTx(TxItem tx) {
    setState(() {
      transactions.insert(0, tx);
    });
  }

  void _openSimulatorSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141824),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void applyPreset(int preset) {
              setState(() {
                if (preset == 1) {
                  selectedContactIndex = 0;
                  prefilledAmount = 40.0;
                  prefilledMessage = '';
                  activeCall = false;
                  urgencyClipboard = false;
                  erraticTyping = false;
                  newLocation = false;
                } else if (preset == 2) {
                  selectedContactIndex = 2;
                  prefilledAmount = 180.0;
                  prefilledMessage = '';
                  activeCall = false;
                  urgencyClipboard = false;
                  erraticTyping = true;
                  newLocation = true;
                } else {
                  selectedContactIndex = 1;
                  prefilledAmount = 450.0;
                  prefilledMessage =
                      'URGENTE: Ganaste un bono en Belo. Transfiere \$450 USDT ahora mismo a @soporte.premio99.';
                  activeCall = true;
                  urgencyClipboard = true;
                  erraticTyping = true;
                  newLocation = false;
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(
                  content: Text('Escenario $preset cargado. Entra a "Enviar" para probar.'),
                  backgroundColor: const Color(0xFF4F46E5),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'SIMULADOR DE RIESGO EN VIVO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFBBF24),
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Escenarios rápidos para el jurado',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => applyPreset(1),
                            child: const Text('1. Habitual ✅', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => applyPreset(2),
                            child: const Text('2. Media ⚠️', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => applyPreset(3),
                            child: const Text('3. Estafa 🚨', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('📞 Llamada telefónica activa'),
                      subtitle: const Text('Detecta presión por voz mientras opera'),
                      value: activeCall,
                      onChanged: (v) {
                        setState(() => activeCall = v);
                        setModalState(() {});
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('📋 Enlace sospechoso en portapapeles'),
                      value: urgencyClipboard,
                      onChanged: (v) {
                        setState(() => urgencyClipboard = v);
                        setModalState(() {});
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('⚡ Escritura errática bajo estrés'),
                      value: erraticTyping,
                      onChanged: (v) {
                        setState(() => erraticTyping = v);
                        setModalState(() {});
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('🌍 Ubicación o red inusual'),
                      value: newLocation,
                      onChanged: (v) {
                        setState(() => newLocation = v);
                        setModalState(() {});
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openSendFlow() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SendScreen(
          balanceUsdt: balanceUsdt,
          contacts: contacts,
          initialContactIndex: selectedContactIndex,
          initialAmount: prefilledAmount,
          initialMessage: prefilledMessage,
          activeCall: activeCall,
          urgencyClipboard: urgencyClipboard,
          erraticTyping: erraticTyping,
          newLocation: newLocation,
          onTransferSuccess: (amount, contact) {
            setState(() {
              balanceUsdt = double.parse((balanceUsdt - amount).toStringAsFixed(2));
            });
            _addTx(
              TxItem(
                icon: '💸',
                title: 'Envío a ${contact.belotag}',
                subtitle: 'Ahora • ${contact.country} (Verificado)',
                amount: '-\$${amount.toStringAsFixed(2)} USDT',
              ),
            );
          },
          onMoveToVault: (amount, score) {
            setState(() {
              balanceUsdt = double.parse((balanceUsdt - amount).toStringAsFixed(2));
              vaultUsdt = double.parse((vaultUsdt + amount).toStringAsFixed(2));
            });
            _addTx(
              TxItem(
                icon: '🛡️',
                title: 'Frenado -> Reserva USDT',
                subtitle: 'Ahora • Protegido (Riesgo $score/100)',
                amount: '\$${amount.toStringAsFixed(2)} USDT',
                isPositive: true,
              ),
            );
          },
          onCancelScam: (contact) {
            _addTx(
              TxItem(
                icon: '🛑',
                title: 'Estafa evitada (${contact.belotag})',
                subtitle: 'Ahora • Bloqueado por Escudo IA',
                amount: '\$0.00 USDT',
              ),
            );
          },
        ),
      ),
    );
  }

  void _openQrPayDialog() {
    double qrAmount = 12.0;
    String merchant = '🇧🇷 Mercado Paulista • São Paulo (Pix BRL)';
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDlgState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF141824),
              title: const Text('📷 Pago QR Transfronterizo'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: merchant,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                        value: '🇧🇷 Mercado Paulista • São Paulo (Pix BRL)',
                        child: Text('🇧🇷 Mercado Paulista (Pix BRL)'),
                      ),
                      DropdownMenuItem(
                        value: '🇨🇴 Juan Valdez • Bogotá (QR Colombia)',
                        child: Text('🇨🇴 Juan Valdez (QR Colombia)'),
                      ),
                      DropdownMenuItem(
                        value: '🇦🇷 Café Palermo • Buenos Aires (QR)',
                        child: Text('🇦🇷 Café Palermo (QR Argentina)'),
                      ),
                    ],
                    onChanged: (v) => setDlgState(() => merchant = v!),
                  ),
                  const SizedBox(height: 16),
                  Text('Total a pagar: \$${qrAmount.toStringAsFixed(2)} USDT',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Slider(
                    value: qrAmount,
                    min: 2,
                    max: 50,
                    divisions: 48,
                    onChanged: (v) => setDlgState(() => qrAmount = v),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      balanceUsdt = double.parse((balanceUsdt - qrAmount).toStringAsFixed(2));
                    });
                    _addTx(
                      TxItem(
                        icon: '📷',
                        title: merchant.split('•')[0].trim(),
                        subtitle: 'Ahora • Pago QR sin comisión FX',
                        amount: '-\$${qrAmount.toStringAsFixed(2)} USDT',
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Pagar ahora'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openVaultDialog() {
    double saveAmount = 25.0;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDlgState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF141824),
              title: const Text('🛡️ Reserva Protegida USDT'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Protege tus ahorros de la inflación ganando 10% anual sin plazos forzosos.',
                    style: TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                  const SizedBox(height: 16),
                  Text('Guardar: \$${saveAmount.toStringAsFixed(2)} USDT',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Slider(
                    value: saveAmount,
                    min: 5,
                    max: 150,
                    divisions: 29,
                    onChanged: (v) => setDlgState(() => saveAmount = v),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      balanceUsdt = double.parse((balanceUsdt - saveAmount).toStringAsFixed(2));
                      vaultUsdt = double.parse((vaultUsdt + saveAmount).toStringAsFixed(2));
                    });
                    _addTx(
                      TxItem(
                        icon: '🛡️',
                        title: 'Depósito a Reserva Protegida',
                        subtitle: 'Ahora • Generando 10% APY',
                        amount: '\$${saveAmount.toStringAsFixed(2)} USDT',
                        isPositive: true,
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Guardar en Bóveda'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localAmount = balanceUsdt * (fxRates[selectedCurrency] ?? 4180.0);

    // Centramos la interfaz en ancho móvil (430px) para que luzca como app nativa en Chrome o celular
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF111522),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                children: [
                  // Cabecera tipo Nequi/Belo
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'belo • sin fronteras',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF818CF8),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              'Hola, @mateo.silva 🇨🇴',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        FilledButton.tonalIcon(
                          onPressed: _openSimulatorSheet,
                          icon: Icon(
                            activeCall ? Icons.phone_in_talk : Icons.tune,
                            size: 16,
                            color: activeCall ? Colors.amber : null,
                          ),
                          label: Text(activeCall ? 'En llamada' : 'Simulador',
                              style: const TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      children: [
                        // Tarjeta Principal de Saldo
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Saldo disponible (USDT)',
                                    style: TextStyle(fontSize: 12, color: Colors.white70),
                                  ),
                                  Row(
                                    children: [
                                      DropdownButton<String>(
                                        value: selectedCurrency,
                                        underline: const SizedBox(),
                                        dropdownColor: const Color(0xFF1E1B4B),
                                        style: const TextStyle(
                                            fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                        items: const [
                                          DropdownMenuItem(value: 'COP', child: Text('🇨🇴 COP')),
                                          DropdownMenuItem(value: 'ARS', child: Text('🇦🇷 ARS')),
                                          DropdownMenuItem(value: 'BRL', child: Text('🇧🇷 BRL')),
                                        ],
                                        onChanged: (v) => setState(() => selectedCurrency = v!),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          hideBalance ? Icons.visibility_off : Icons.visibility,
                                          size: 18,
                                        ),
                                        onPressed: () => setState(() => hideBalance = !hideBalance),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Text(
                                hideBalance ? '••••••' : '\$${balanceUsdt.toStringAsFixed(2)} USDT',
                                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
                              ),
                              Text(
                                hideBalance
                                    ? '••••••'
                                    : '≈ \$${localAmount.toStringAsFixed(0)} $selectedCurrency al instante',
                                style: const TextStyle(fontSize: 13, color: Colors.white70),
                              ),
                              const Divider(color: Colors.white24, height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    hideBalance
                                        ? '🔒 Reserva: ••••'
                                        : '🔒 Reserva: \$${vaultUsdt.toStringAsFixed(2)} USDT',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const Text(
                                    '+10% APY',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF6EE7B7),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Botonera de 4 acciones rápidas
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _ActionPill(
                              icon: Icons.send_rounded,
                              label: 'Enviar',
                              onTap: _openSendFlow,
                            ),
                            _ActionPill(
                              icon: Icons.qr_code_scanner_rounded,
                              label: 'Pagar QR',
                              onTap: _openQrPayDialog,
                            ),
                            _ActionPill(
                              icon: Icons.shield_rounded,
                              label: 'Bóveda',
                              onTap: _openVaultDialog,
                            ),
                            _ActionPill(
                              icon: Icons.school_rounded,
                              label: '1ra Vez',
                              isActive: beginnerMode,
                              onTap: () => setState(() => beginnerMode = !beginnerMode),
                            ),
                          ],
                        ),

                        if (beginnerMode) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFF38BDF8)),
                            ),
                            child: const Text(
                              '🎓 Guía Sin Banco: Tus USDT son dólares digitales (1 a 1 con el dólar). '
                              'Úsalos para mandar plata gratis a otro país, pagar con QR en comercios o proteger '
                              'tus ahorros de la inflación sin tener cuenta bancaria.',
                              style: TextStyle(fontSize: 12, height: 1.4),
                            ),
                          ),
                        ],

                        if (activeCall) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.amber),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.warning_amber_rounded, color: Colors.amber),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Llamada activa detectada: el Escudo Contextual protegerá tus envíos contra presión telefónica.',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 20),
                        const Text(
                          'Movimientos recientes',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),

                        ...transactions.map(
                          (tx) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF181D2F),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Text(tx.icon, style: const TextStyle(fontSize: 22)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(tx.title,
                                          style: const TextStyle(
                                              fontSize: 13, fontWeight: FontWeight.w600)),
                                      Text(tx.subtitle,
                                          style: const TextStyle(
                                              fontSize: 11, color: Colors.white54)),
                                    ],
                                  ),
                                ),
                                Text(
                                  tx.amount,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: tx.isPositive
                                        ? const Color(0xFF34D399)
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  const _ActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 82,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF4F46E5) : const Color(0xFF181D2F),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: Colors.white),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ==============================================================================
// PANTALLA DE ENVÍO + CONEXIÓN CON FASTAPI + PAUSA INTELIGENTE
// ==============================================================================
class SendScreen extends StatefulWidget {
  final double balanceUsdt;
  final List<ContactItem> contacts;
  final int initialContactIndex;
  final double initialAmount;
  final String initialMessage;
  final bool activeCall;
  final bool urgencyClipboard;
  final bool erraticTyping;
  final bool newLocation;
  final void Function(double amount, ContactItem contact) onTransferSuccess;
  final void Function(double amount, int score) onMoveToVault;
  final void Function(ContactItem contact) onCancelScam;

  const SendScreen({
    super.key,
    required this.balanceUsdt,
    required this.contacts,
    required this.initialContactIndex,
    required this.initialAmount,
    required this.initialMessage,
    required this.activeCall,
    required this.urgencyClipboard,
    required this.erraticTyping,
    required this.newLocation,
    required this.onTransferSuccess,
    required this.onMoveToVault,
    required this.onCancelScam,
  });

  @override
  State<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends State<SendScreen> {
  late int contactIndex;
  late TextEditingController amountCtrl;
  late TextEditingController msgCtrl;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    contactIndex = widget.initialContactIndex;
    amountCtrl = TextEditingController(text: widget.initialAmount.toStringAsFixed(0));
    msgCtrl = TextEditingController(text: widget.initialMessage);
  }

  @override
  void dispose() {
    amountCtrl.dispose();
    msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _evaluateAndSend() async {
    final amount = double.tryParse(amountCtrl.text) ?? 0;
    if (amount <= 0 || amount > widget.balanceUsdt) return;

    final contact = widget.contacts[contactIndex];
    setState(() => loading = true);

    Map<String, dynamic> result;
    try {
      // Llama al backend FastAPI en Python
      final res = await http
          .post(
            Uri.parse('http://127.0.0.1:8000/evaluate-risk'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contact_name': contact.name,
              'belotag': contact.belotag,
              'country': contact.country,
              'is_known': contact.isKnown,
              'amount_usdt': amount,
              'scam_message': msgCtrl.text,
              'active_call': widget.activeCall,
              'urgency_clipboard': widget.urgencyClipboard,
              'erratic_typing': widget.erraticTyping,
              'new_location': widget.newLocation,
            }),
          )
          .timeout(const Duration(seconds: 6));

      result = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      // Respaldo automático si el servidor Python aún no está levantado
      final isRisky = widget.activeCall || !contact.isKnown;
      result = {
        'riskLevel': widget.activeCall ? 'HIGH' : (isRisky ? 'MEDIUM' : 'LOW'),
        'score': widget.activeCall ? 88 : (isRisky ? 45 : 10),
        'headline': widget.activeCall
            ? 'Pausa inteligente: llamada sospechosa'
            : 'Transferencia verificada',
        'explanation': widget.activeCall
            ? 'Estás en una llamada activa enviando plata a una cuenta nueva. Verifica con tu familiar antes de continuar.'
            : 'Destinatario frecuente y monto normal.',
        'detectedPatterns': widget.activeCall
            ? ['Llamada telefónica activa', 'Cuenta internacional nueva']
            : ['Contacto habitual'],
      };
    }

    if (!mounted) return;
    setState(() => loading = false);

    if (result['riskLevel'] == 'LOW') {
      widget.onTransferSuccess(amount, contact);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Enviados \$${amount.toStringAsFixed(2)} USDT a ${contact.belotag} al instante!'),
          backgroundColor: const Color(0xFF059669),
        ),
      );
    } else {
      _showShieldDialog(result, amount, contact);
    }
  }

  void _showShieldDialog(Map<String, dynamic> analysis, double amount, ContactItem contact) {
    final bool isHigh = analysis['riskLevel'] == 'HIGH';
    int secondsLeft = isHigh ? 8 : 4;
    bool trustedApproved = false;
    Timer? timer;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDlgState) {
            timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
              if (secondsLeft > 0) {
                setDlgState(() => secondsLeft--);
              } else {
                t.cancel();
              }
            });

            final patterns = List<String>.from(analysis['detectedPatterns'] ?? []);

            return AlertDialog(
              backgroundColor: const Color(0xFF141824),
              title: Row(
                children: [
                  Icon(Icons.shield, color: isHigh ? Colors.redAccent : Colors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      analysis['headline'] ?? 'Alerta de seguridad',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Nivel de riesgo: ${analysis['score']}/100',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isHigh ? Colors.redAccent : Colors.amber,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(analysis['explanation'] ?? '', style: const TextStyle(fontSize: 13)),
                    const SizedBox(height: 12),
                    ...patterns.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $p', style: const TextStyle(fontSize: 12, color: Colors.white70)),
                      ),
                    ),
                    if (isHigh) ...[
                      const Divider(height: 20),
                      OutlinedButton.icon(
                        onPressed: () => setDlgState(() => trustedApproved = true),
                        icon: Icon(trustedApproved ? Icons.check_circle : Icons.family_restroom),
                        label: Text(
                          trustedApproved
                              ? 'Aprobado por @cami.silva ✅'
                              : 'Pedir co-firma a mi hermana (@cami.silva)',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    timer?.cancel();
                    widget.onCancelScam(contact);
                    Navigator.pop(ctx);
                    Navigator.pop(this.context);
                  },
                  child: const Text('Cancelar envío'),
                ),
                FilledButton.tonal(
                  onPressed: () {
                    timer?.cancel();
                    widget.onMoveToVault(amount, analysis['score'] ?? 80);
                    Navigator.pop(ctx);
                    Navigator.pop(this.context);
                  },
                  child: const Text('Guardar en Bóveda 10%'),
                ),
                FilledButton(
                  onPressed: (secondsLeft > 0 || (isHigh && !trustedApproved))
                      ? null
                      : () {
                          timer?.cancel();
                          widget.onTransferSuccess(amount, contact);
                          Navigator.pop(ctx);
                          Navigator.pop(this.context);
                        },
                  child: Text(secondsLeft > 0 ? 'Espera ${secondsLeft}s' : 'Liberar'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) => timer?.cancel());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enviar plata sin fronteras')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Selecciona destinatario por Belotag',
                  style: TextStyle(fontSize: 13, color: Colors.white70)),
              const SizedBox(height: 10),
              ...List.generate(widget.contacts.length, (i) {
                final c = widget.contacts[i];
                final selected = i == contactIndex;
                return GestureDetector(
                  onTap: () => setState(() => contactIndex = i),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFF312E81) : const Color(0xFF181D2F),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? const Color(0xFF6366F1) : Colors.white10,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(c.flag, style: const TextStyle(fontSize: 24)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('${c.belotag} • ${c.country}',
                                  style: const TextStyle(fontSize: 12, color: Colors.white60)),
                            ],
                          ),
                        ),
                        Chip(
                          label: Text(c.isKnown ? 'Frecuente' : 'Nuevo',
                              style: const TextStyle(fontSize: 11)),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto a enviar (USDT • 0% comisión)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: msgCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: '¿Te pidieron este envío por WhatsApp/SMS? Pégalo aquí (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: loading ? null : _evaluateAndSend,
                icon: const Icon(Icons.send),
                label: Text(loading ? 'Analizando con IA...' : 'Continuar envío'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}