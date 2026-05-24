class ApiConfig {
  // URL de ton backend Railway
  static const String baseUrl = 
    "https://clearvoice-backend-production.up.railway.app";

  // Endpoints Auth
  static const String inscription = "$baseUrl/auth/inscription";
  static const String connexion   = "$baseUrl/auth/connexion";
  static const String profil      = "$baseUrl/auth/profil";

  // Endpoints Conversion
  static const String conversion        = "$baseUrl/conversion/convertir";
  static const String conversionHistory = "$baseUrl/conversion/historique";

  // Endpoints Détection
  static const String detection        = "$baseUrl/detection/analyser";
  static const String detectionHistory = "$baseUrl/detection/historique";

  // Endpoints TTS
  static const String tts        = "$baseUrl/tts/synthesiser";
  static const String ttsHistory = "$baseUrl/tts/historique";

  // Endpoints Training
  static const String trainingSession  = "$baseUrl/training/nouvelle-session";
  static const String trainingSoumettre = "$baseUrl/training/soumettre-audio";
  static const String trainingHistory  = "$baseUrl/training/historique";

  // Historique global
  static const String historique = "$baseUrl/history";
}