using UnityEngine;

namespace SpriteDev
{
    /// <summary>
    /// Plays a Sprite[] as a looping (or one-shot) flipbook on a SpriteRenderer.
    /// No Animator, no Animator Controller, no state machine asset — an Animator
    /// for a four-frame idle is a lot of machinery for very little.
    ///
    /// Usage: put this on a GameObject with a SpriteRenderer, slice the sheet with
    /// Sprite Mode: Multiple, drag the sprites into <see cref="frames"/>, set fps.
    ///
    /// Pivot: set Bottom on the sprite importer, not Center, or a grounded
    /// character will drift vertically between frames.
    /// </summary>
    [RequireComponent(typeof(SpriteRenderer))]
    public class Flipbook : MonoBehaviour
    {
        [Tooltip("Frames in playback order.")]
        public Sprite[] frames;

        [Tooltip("Frames per second.")]
        public float fps = 12f;

        [Tooltip("Loop, or hold the last frame.")]
        public bool loop = true;

        [Tooltip("Play on Awake.")]
        public bool playOnAwake = true;

        [Tooltip("Randomise the starting frame so a crowd of the same enemy is not in lockstep.")]
        public bool randomStart = false;

        SpriteRenderer _renderer;
        float _time;
        int _index = -1;
        bool _playing;

        public bool IsPlaying => _playing;
        public int CurrentFrame => _index;

        void Awake()
        {
            _renderer = GetComponent<SpriteRenderer>();
            if (frames != null && frames.Length > 0 && _renderer.sprite == null)
                _renderer.sprite = frames[0];
        }

        void OnEnable()
        {
            if (playOnAwake)
                Play(randomStart && frames != null && frames.Length > 0
                    ? Random.Range(0, frames.Length)
                    : 0);
        }

        public void Play(int startFrame = 0)
        {
            if (frames == null || frames.Length == 0) return;
            _index = Mathf.Clamp(startFrame, 0, frames.Length - 1);
            _time = 0f;
            _playing = true;
            _renderer.sprite = frames[_index];
        }

        public void Stop() => _playing = false;

        public void SetFrames(Sprite[] newFrames)
        {
            frames = newFrames;
            Play(0);
        }

        void Update()
        {
            if (!_playing || frames == null || frames.Length <= 1 || fps <= 0f) return;

            _time += Time.deltaTime * fps;
            var step = Mathf.FloorToInt(_time);

            if (loop)
            {
                step %= frames.Length;
            }
            else if (step >= frames.Length - 1)
            {
                step = frames.Length - 1;
                _playing = false;
            }

            if (step == _index) return;
            _index = step;
            _renderer.sprite = frames[_index];
        }
    }
}
