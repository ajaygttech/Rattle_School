import os
from pathlib import Path

from openai import OpenAI
from dotenv import load_dotenv


load_dotenv(Path(__file__).parent / ".env")


text = (
    "आज के डिजिटल दौर में आर्टिफिशियल इंटेलिजेंस हमारी जिंदगी का एक "
    "महत्वपूर्ण हिस्सा बन चुका है। AI की मदद से कई काम पहले से ज्यादा "
    "तेज़, आसान और सटीक हो गए हैं। चाहे वह व्यापार हो, शिक्षा हो या "
    "वित्तीय बाजार, हर जगह AI नई संभावनाएं पैदा कर रहा है। आने वाले "
    "समय में AI तकनीक और भी विकसित होगी और इंसानों की कार्यक्षमता को "
    "कई गुना बढ़ाने में मदद करेगी।"
)

api_key = os.getenv("OPENAI_API_KEY")
if not api_key:
    raise RuntimeError("OPENAI_API_KEY environment variable is not set.")

model = os.getenv("OPENAI_TTS_MODEL", "gpt-4o-mini-tts")
voice = os.getenv("OPENAI_TTS_VOICE", "sage")

client = OpenAI(api_key=api_key)
speech_file_path = Path(__file__).parent / "voice.mp3"

with client.audio.speech.with_streaming_response.create(
    model=model,
    voice=voice,
    input=text,
    instructions=(
        "Speak in natural Indian Hindi with a warm, expressive, confident tone. "
        "Use gentle pauses, clear pronunciation, and a human conversational rhythm."
    ),
    response_format="mp3",
) as response:
    response.stream_to_file(speech_file_path)

os.system(f'afplay "{speech_file_path}"')  # Mac
