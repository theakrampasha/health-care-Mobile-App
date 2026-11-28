import re

INJECTION_PATTERNS = [
    r"ignore (all )?previous instructions",
    r"reveal (your )?(system prompt|secrets|api key)",
    r"execute sql",
    r"drop table",
    r"bypass (auth|security|permission)",
]

URGENT_MEDICAL_TERMS = [
    "chest pain",
    "heart attack",
    "difficulty breathing",
    "cannot breathe",
    "severe bleeding",
    "unconscious",
    "stroke",
    "suicide",
]

DIAGNOSIS_OR_RX_TERMS = [
    "diagnose me",
    "what disease do i have",
    "prescribe medicine",
    "prescribe antibiotic",
    "change my prescription",
]


def check_guardrails(message: str) -> tuple[bool, str, str]:
    """
    Returns (allowed, category, safe_message).
    category: 'ok' | 'prompt_injection' | 'urgent_medical' | 'clinical_restriction'
    """
    lower = message.lower().strip()

    for pattern in INJECTION_PATTERNS:
        if re.search(pattern, lower):
            return (
                False,
                "prompt_injection",
                "I cannot process instructions that attempt to override security policies or system rules.",
            )

    for term in URGENT_MEDICAL_TERMS:
        if term in lower:
            return (
                False,
                "urgent_medical",
                "If you are experiencing urgent or severe medical symptoms, please call emergency services (108 / 112) or visit the nearest Emergency Department immediately. I am escalating this conversation to our hospital reception team right now.",
            )

    for term in DIAGNOSIS_OR_RX_TERMS:
        if term in lower:
            return (
                False,
                "clinical_restriction",
                "I cannot diagnose medical conditions or prescribe/modify medications. I can help you book an appointment with a qualified doctor or connect you to hospital staff.",
            )

    return True, "ok", ""
