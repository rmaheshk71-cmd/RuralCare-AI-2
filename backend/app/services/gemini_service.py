import os
import json
from google import genai
from typing import Dict, Any, List

class GeminiService:
    @staticmethod
    def _fallback_triage(
        symptoms: List[str], 
        temp: float, 
        hr: int, 
        bp: str, 
        o2: int, 
        is_pregnant: bool,
        history: str = "",
        medicines: str = ""
    ) -> Dict[str, Any]:
        """
        Smart rules-based triage in case Gemini API is unavailable.
        Analyzes vitals and symptoms to output consistent clinical classifications.
        """
        # Parse Blood Pressure
        systolic, diastolic = 120, 80
        try:
            if "/" in bp:
                parts = bp.split("/")
                systolic = int(parts[0].strip())
                diastolic = int(parts[1].strip())
        except Exception:
            pass

        # Assess risk triggers
        critical_triggers = []
        high_triggers = []
        medium_triggers = []

        # O2 Saturation
        if o2 < 90:
            critical_triggers.append(f"Critical oxygen saturation: {o2}%")
        elif o2 < 94:
            high_triggers.append(f"Low oxygen saturation: {o2}%")

        # Heart Rate
        if hr > 130 or hr < 45:
            critical_triggers.append(f"Critical heart rate: {hr} bpm")
        elif hr > 100 or hr < 55:
            high_triggers.append(f"Abnormal heart rate: {hr} bpm")

        # Temperature (Fahrenheit or Celsius)
        # Normalize temp to Fahrenheit
        norm_temp = temp
        if temp < 45.0: # assume Celsius
            norm_temp = (temp * 9/5) + 32
        
        if norm_temp >= 104.0 or norm_temp < 95.0:
            critical_triggers.append(f"Dangerous body temperature: {temp}°")
        elif norm_temp >= 101.5 or norm_temp <= 96.0:
            high_triggers.append(f"High fever / hypothermia: {temp}°")
        elif norm_temp >= 99.5:
            medium_triggers.append(f"Mild fever: {temp}°")

        # Blood Pressure
        if systolic >= 180 or diastolic >= 110 or systolic < 80:
            critical_triggers.append(f"Hypertensive Crisis / Shock BP: {bp}")
        elif systolic >= 140 or diastolic >= 90:
            high_triggers.append(f"Stage 2 Hypertension BP: {bp}")
        elif systolic >= 130 or diastolic >= 85:
            medium_triggers.append(f"Prehypertension BP: {bp}")

        # Symptoms and pregnancy weighting
        symptoms_lower = [s.lower() for s in symptoms]
        severe_symptoms = ["chest pain", "difficulty breathing", "severe bleeding", "unconsciousness", "stroke", "poisoning", "severe abdominal pain"]
        moderate_symptoms = ["moderate pain", "persistent vomiting", "dizziness", "high fever", "productive cough"]
        
        has_severe_symptom = any(s in symptoms_lower for s in severe_symptoms)
        has_moderate_symptom = any(s in symptoms_lower for s in moderate_symptoms)

        if has_severe_symptom:
            critical_triggers.append("Presence of life-threatening symptom")
        elif has_moderate_symptom:
            high_triggers.append("Presence of significant symptom")

        if is_pregnant:
            if has_moderate_symptom or len(high_triggers) > 0:
                critical_triggers.append("Pregnancy with high risk markers")
            elif len(medium_triggers) > 0 or len(symptoms) > 0:
                high_triggers.append("Pregnancy with mild triage markers")

        # Determine overall risk
        if len(critical_triggers) > 0:
            risk = "CRITICAL"
            referral = True
            confidence = 0.90
            tests = "Complete Blood Count (CBC), Arterial Blood Gas (ABG), ECG, Chest X-ray"
            first_aid = "Keep patient calm, admin oxygen if breathing compromised, prepare immediate transport. Do not give oral fluids if unconscious."
            explanation = "Clinical indicators: " + ", ".join(critical_triggers) + ". Emergency clinical status."
            pred = "Acute Cardiorespiratory Distress / Hypertensive Emergency" if has_severe_symptom else "Severe Sepsis Risk"
        elif len(high_triggers) > 0:
            risk = "HIGH"
            referral = True
            confidence = 0.85
            tests = "Basic Metabolic Panel (BMP), CBC, Blood Culture (if fever), Chest X-Ray"
            first_aid = "Hydrate patient, administer paracetamol for fever, monitor vitals hourly, schedule referral visit."
            explanation = "Clinical indicators: " + ", ".join(high_triggers) + ". Patient requires professional evaluation within 24 hours."
            pred = "Acute Infection / Severe Asthma Flare" if "breathing" in str(symptoms_lower) else "Uncontrolled Systemic Infection"
        elif len(medium_triggers) > 0 or has_moderate_symptom:
            risk = "MEDIUM"
            referral = False
            confidence = 0.80
            tests = "Rapid Diagnostic Tests (Malaria/Dengue if endemic), Routine Urinalysis"
            first_aid = "Rest, adequate oral rehydration therapy, monitoring vitals daily."
            explanation = "Vitals are moderately elevated. No red-flag symptoms present."
            pred = "Viral Gastroenteritis / Moderate Bronchitis / Urinary Tract Infection"
        else:
            risk = "LOW"
            referral = False
            confidence = 0.95
            tests = "None immediately required. Routine physical checkup."
            first_aid = "Standard rest, healthy nutrition, follow up if symptoms persist beyond 3 days."
            explanation = "Vitals are normal. Symptoms are mild and non-systemic."
            pred = "Common Cold / Mild Muscle Strain / Fatigue"

        return {
            "risk_level": risk,
            "disease_prediction": pred,
            "confidence": confidence,
            "first_aid": first_aid,
            "recommended_tests": tests,
            "referral_required": referral,
            "explanation": f"[Rule-Based Fallback Engine] {explanation} (History: {history or 'None'}, Medicines: {medicines or 'None'})"
        }

    @classmethod
    def analyze_triage(
        cls,
        symptoms: List[str],
        temp: float,
        hr: int,
        bp: str,
        o2: int,
        is_pregnant: bool,
        history: str = "",
        medicines: str = "",
        api_key_override: str = None
    ) -> Dict[str, Any]:
        """
        Main interface function. Toggles between Gemini analysis and rule-based fallback.
        """
        api_key = api_key_override or os.environ.get("GEMINI_API_KEY")

        if not api_key:
            # Fallback directly
            return cls._fallback_triage(symptoms, temp, hr, bp, o2, is_pregnant, history, medicines)

        try:
            client = genai.Client(api_key=api_key)
            
            prompt = f"""
            You are an advanced medical diagnostic assistant for rural clinics. 
            Evaluate the following patient vitals and clinical signs:
            
            - Symptoms: {", ".join(symptoms)}
            - Temperature: {temp}
            - Heart Rate: {hr} bpm
            - Blood Pressure: {bp}
            - Oxygen Level (SPO2): {o2}%
            - Patient is Pregnant: {is_pregnant}
            - Patient Medical History: {history or 'None'}
            - Current Medicines: {medicines or 'None'}
            
            Based on this information, perform a clinical risk assessment and return a JSON object with the exact keys:
            - "risk_level": Must be one of "LOW", "MEDIUM", "HIGH", or "CRITICAL".
            - "disease_prediction": A string identifying potential diseases or clinical syndromes.
            - "confidence": A float between 0.0 and 1.0 indicating confidence.
            - "first_aid": A detailed, actionable string giving immediate first aid instructions for a rural worker.
            - "recommended_tests": A string list of medical tests recommended next.
            - "referral_required": A boolean value indicating if referral to a secondary/tertiary hospital is necessary.
            - "explanation": A detailed clinical explanation of why you classified the patient at this risk level, mentioning relevant vitals and symptoms.
            
            Do not include any markdown format tags like ```json or pre-text. Return ONLY valid JSON.
            """
            
            response = client.models.generate_content(
                model="gemini-2.5-flash",
                contents=prompt,
            )
            text_result = response.text.strip()
            
            # Clean possible markdown wrap
            if text_result.startswith("```"):
                lines = text_result.split("\n")
                if lines[0].startswith("```"):
                    lines = lines[1:]
                if lines[-1].startswith("```"):
                    lines = lines[:-1]
                text_result = "\n".join(lines).strip()
                
            data = json.loads(text_result)
            return data
            
        except Exception as e:
            print(f"Gemini API Error: {str(e)}. Falling back to local rules-based triage.")
            # Fallback in case of API limits or errors
            fallback_data = cls._fallback_triage(symptoms, temp, hr, bp, o2, is_pregnant, history, medicines)
            fallback_data["explanation"] = f"Fallback due to API error ({str(e)}). " + fallback_data["explanation"]
            return fallback_data
