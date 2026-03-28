#!/bin/bash

# Script de vérification de santé de l'application
# Vérifie si l'application Spring Boot est disponible sur http://localhost:8085/actuator/health


echo "🔍 Vérification de l'état de l'application"


# URL du health check
HEALTH_URL="http://localhost:8085/actuator/health"

# Effectuer la requête curl avec timeout de 5 secondes
echo "📡 Test de connexion sur $HEALTH_URL ..."
echo ""

# Exécuter le curl et capturer la réponse et le code HTTP
HTTP_RESPONSE=$(curl -s -o /tmp/health_response.txt -w "%{http_code}" --max-time 5 "$HEALTH_URL" 2>/dev/null)
CURL_EXIT_CODE=$?

# Vérifier si curl a réussi
if [ $CURL_EXIT_CODE -ne 0 ]; then
    echo "❌ ERREUR : Impossible de contacter l'application"
    echo "   Code d'erreur curl : $CURL_EXIT_CODE"
    echo ""
    echo "🔧 Vérifications :"
    echo "   - L'application est-elle démarrée ? (./scripts/run.sh)"
    echo "   - Le port 8085 est-il utilisé ? (netstat -ano | grep 8085)"
    echo "   - Le endpoint /actuator/health est-il activé ?"
    exit 1
fi

# Vérifier le code HTTP
if [ "$HTTP_RESPONSE" -eq 200 ]; then
    echo "✅ SUCCÈS : Application disponible (HTTP $HTTP_RESPONSE)"
    echo ""
    echo "📊 Réponse du service :"
    echo "-----------------------------------------"
    cat /tmp/health_response.txt | python3 -m json.tool 2>/dev/null || cat /tmp/health_response.txt
    echo "-----------------------------------------"
    echo ""
    echo "🎉 L'application fonctionne correctement !"
    rm -f /tmp/health_response.txt
    exit 0
else
    echo "❌ ÉCHEC : Application indisponible (HTTP $HTTP_RESPONSE)"
    echo ""
    echo "📝 Réponse reçue :"
    echo "-----------------------------------------"
    cat /tmp/health_response.txt
    echo "-----------------------------------------"
    echo ""
    echo "🔧 Vérifiez les logs avec : ./scripts/logs.sh"
    rm -f /tmp/health_response.txt
    exit 1
fi
