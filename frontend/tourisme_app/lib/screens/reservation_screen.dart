import 'package:flutter/material.dart';
import '../models/hotel.dart';
import '../services/reservation_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/kit.dart';

const paymentLabels = {
  "CARTE": "Carte bancaire",
  "WAVE": "Wave",
  "ORANGE_MONEY": "Orange Money",
  "SUR_PLACE": "Paiement sur place",
};

class ReservationScreen extends StatefulWidget {
  final Hotel hotel;
  final String token;

  const ReservationScreen({super.key, required this.hotel, required this.token});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  DateTime? checkIn;
  DateTime? checkOut;
  int guests = 1;
  String payment = "WAVE";
  bool _sending = false;

  static const _logos = {
    "WAVE": "assets/payments/wave.png",
    "ORANGE_MONEY": "assets/payments/orange_money.png",
  };

  int get _nights => checkIn == null || checkOut == null
      ? 0
      : DateTime.utc(checkOut!.year, checkOut!.month, checkOut!.day)
          .difference(DateTime.utc(checkIn!.year, checkIn!.month, checkIn!.day))
          .inDays;

  Future<void> _pick(bool arrival) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = arrival ? today : (checkIn ?? today).add(const Duration(days: 1));
    final current = arrival ? checkIn : checkOut;
    final picked = await showDatePicker(
      context: context,
      initialDate: current != null && !current.isBefore(first) ? current : first,
      firstDate: first,
      lastDate: DateTime(now.year + 2, 12, 31),
      helpText: arrival ? "Arrivée" : "Départ",
      cancelText: "Annuler",
      confirmText: "Choisir",
    );
    if (picked == null) return;
    setState(() {
      if (arrival) {
        checkIn = picked;
        if (checkOut == null || !checkOut!.isAfter(picked)) checkOut = picked.add(const Duration(days: 1));
      } else {
        checkOut = picked;
      }
    });
  }

  Future<void> _confirm() async {
    setState(() => _sending = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ReservationService().createReservation(
        widget.hotel.id,
        checkIn!,
        checkOut!,
        guests,
        payment,
        widget.token,
      );
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text("Demande envoyée. L'hôtel te répond dans tes notifications.")),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(SnackBar(content: Text(e.toString().replaceFirst("Exception: ", ""))));
    }
  }

  String _date(DateTime? date) {
    if (date == null) return "Choisir";
    const months = ["janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc."];
    return "${date.day} ${months[date.month - 1]}";
  }

  @override
  Widget build(BuildContext context) {
    final ready = _nights > 0;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(widget.hotel.name, style: AppTheme.display(size: 36)),
          const SizedBox(height: 8),
          Text(
            "${money(widget.hotel.price)} la nuit, ${widget.hotel.city}",
            style: const TextStyle(color: AppColors.muted, fontSize: 16),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(child: _dateField("Arrivée", checkIn, () => _pick(true))),
              const SizedBox(width: 10),
              Expanded(child: _dateField("Départ", checkOut, () => _pick(false))),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                const Expanded(
                  child: Text("Voyageurs", style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                ),
                IconButton(
                  tooltip: "Retirer un voyageur",
                  onPressed: guests > 1 ? () => setState(() => guests--) : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                SizedBox(
                  width: 36,
                  child: Text("$guests", textAlign: TextAlign.center, style: AppTheme.display(size: 26)),
                ),
                IconButton(
                  tooltip: "Ajouter un voyageur",
                  onPressed: guests < 10 ? () => setState(() => guests++) : null,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ),
          const Divider(),
          const SizedBox(height: 28),
          Text("Paiement", style: AppTheme.display(size: 26)),
          const SizedBox(height: 4),
          const Text(
            "Paiement fictif : aucune somme n'est débitée.",
            style: TextStyle(color: AppColors.muted, fontSize: 15),
          ),
          const SizedBox(height: 10),
          for (final e in paymentLabels.entries) _paymentRow(e.key, e.value),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.field,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ready ? money(widget.hotel.price * _nights) : "Total", style: AppTheme.display(size: 24)),
                      Text(
                        ready ? plural(_nights, "nuit") : "Choisis tes dates",
                        style: const TextStyle(color: AppColors.muted, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: ready && !_sending ? _confirm : null,
                    child: Text(_sending ? "Envoi…" : "Demander"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateField(String label, DateTime? date, VoidCallback onTap) {
    return Material(
      color: AppColors.field,
      shape: RoundedRectangleBorder(
        borderRadius: AppTheme.corners,
        side: BorderSide(color: date == null ? AppColors.line : AppColors.ocean, width: date == null ? 1 : 2),
      ),
      child: InkWell(
        borderRadius: AppTheme.corners,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 15)),
              const SizedBox(height: 4),
              Text(_date(date), style: AppTheme.display(size: 26)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _paymentRow(String value, String label) {
    final logo = _logos[value];
    return RadioListTile<String>(
      value: value,
      groupValue: payment,
      onChanged: (v) => setState(() => payment = v!),
      contentPadding: EdgeInsets.zero,
      activeColor: AppColors.ocean,
      title: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      secondary: logo == null
          ? null
          : ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(logo, width: 36, height: 36, fit: BoxFit.cover),
            ),
    );
  }
}
