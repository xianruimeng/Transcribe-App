#!/usr/bin/env python3
"""
MLX Whisper transcription script for the native macOS app.
This script is called by the Swift app to perform local transcription using MLX.
"""

import sys
import os
import argparse
from pathlib import Path

def transcribe_with_mlx(audio_file_path, model_name="whisper-large-v3-turbo"):
    """
    Transcribe audio file using MLX Whisper.
    
    Args:
        audio_file_path (str): Path to the audio file
        model_name (str): Whisper model to use
    
    Returns:
        str: Transcribed text
    """
    try:
        import mlx_whisper
        
        # Use MLX community models for MLX Whisper
        model_mapping = {
            "whisper-tiny": "mlx-community/whisper-tiny",
            "whisper-base": "mlx-community/whisper-base",
            "whisper-small": "mlx-community/whisper-small", 
            "whisper-medium": "mlx-community/whisper-medium",
            "whisper-large": "mlx-community/whisper-large-v2",
            "whisper-large-v2": "mlx-community/whisper-large-v2",
            "whisper-large-v3": "mlx-community/whisper-large-v3",
            "whisper-large-v3-turbo": "mlx-community/whisper-large-v3-turbo"
        }
        
        # Map model name to MLX community version
        if model_name in model_mapping:
            model_path = model_mapping[model_name]
        elif model_name.startswith("mlx-community/"):
            model_path = model_name
        else:
            # Fallback to tiny model if unknown
            model_path = "mlx-community/whisper-tiny"
        
        # Transcribe the audio using MLX Whisper
        result = mlx_whisper.transcribe(
            audio_file_path,
            path_or_hf_repo=model_path,
            verbose=False
        )
        
        return result["text"].strip()
        
    except ImportError:
        return "ERROR: MLX Whisper not installed. Please install with: pip install mlx-whisper"
    except Exception as e:
        return f"ERROR: Transcription failed: {str(e)}"

def main():
    parser = argparse.ArgumentParser(description="Transcribe audio using MLX Whisper")
    parser.add_argument("audio_file", help="Path to audio file")
    parser.add_argument("model", nargs="?", default="whisper-large-v3-turbo", 
                       help="Whisper model to use (default: whisper-large-v3-turbo)")
    
    args = parser.parse_args()
    
    # Check if audio file exists
    if not os.path.exists(args.audio_file):
        print(f"ERROR: Audio file not found: {args.audio_file}")
        sys.exit(1)
    
    # Perform transcription
    transcription = transcribe_with_mlx(args.audio_file, args.model)
    
    # Output the result
    print(transcription)
    
    # Exit with error code if transcription failed
    if transcription.startswith("ERROR:"):
        sys.exit(1)

if __name__ == "__main__":
    main()