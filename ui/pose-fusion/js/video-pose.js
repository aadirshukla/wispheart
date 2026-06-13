/**
 * VideoPose — Real TensorFlow.js MoveNet single-pose estimation on the webcam.
 *
 * Replaces the fabricated motion-grid "skeleton" with a trained MoveNet
 * SinglePose Lightning model. Outputs keypoints already normalized to
 * [0,1] with COCO names, matching what CanvasRenderer.drawSkeleton consumes.
 *
 * Depends on the globals `tf` and `poseDetection`, which are loaded via the
 * pinned CDN <script> tags in pose-fusion.html (BEFORE the module entrypoint).
 */

export class VideoPose {
  constructor() {
    this.detector = null;
    this.ready = false;
    this.busy = false;
    this.latest = [];        // latest normalized keypoints (COCO order)
    this.meanScore = 0;      // mean keypoint confidence of latest pose
    this.error = null;
  }

  /**
   * Load the WebGL backend and create the MoveNet SinglePose Lightning detector.
   * First call fetches ~5MB of model weights from the CDN, then it is cached.
   */
  async init() {
    if (typeof tf === 'undefined' || typeof poseDetection === 'undefined') {
      this.error = 'tf/poseDetection globals not loaded (check CDN script tags)';
      console.error('[VideoPose]', this.error);
      return false;
    }
    try {
      await tf.setBackend('webgl');
      await tf.ready();
      this.detector = await poseDetection.createDetector(
        poseDetection.SupportedModels.MoveNet,
        {
          modelType: poseDetection.movenet.modelType.SINGLEPOSE_LIGHTNING,
          enableSmoothing: true,
        }
      );
      this.ready = true;
      console.log('[VideoPose] MoveNet SinglePose Lightning ready (backend:', tf.getBackend(), ')');
      return true;
    } catch (err) {
      this.error = err.message;
      console.error('[VideoPose] init failed:', err);
      return false;
    }
  }

  /**
   * Run pose estimation on a video element.
   * @param {HTMLVideoElement} videoEl
   * @returns {Promise<Array<{x:number,y:number,confidence:number,name:string}>>}
   *          Normalized [0,1] keypoints in COCO order (empty if no pose).
   */
  async detect(videoEl) {
    if (!this.ready || !this.detector || !videoEl) return this.latest;
    // Guard: video must have real frame dimensions before inference.
    if (!videoEl.videoWidth || videoEl.videoWidth <= 0 || !videoEl.videoHeight) {
      return this.latest;
    }
    if (this.busy) return this.latest;
    this.busy = true;
    try {
      const poses = await this.detector.estimatePoses(videoEl, { flipHorizontal: false });
      if (poses && poses.length > 0 && poses[0].keypoints) {
        const vw = videoEl.videoWidth;
        const vh = videoEl.videoHeight;
        const kps = poses[0].keypoints.map((kp) => ({
          x: kp.x / vw,
          y: kp.y / vh,
          confidence: kp.score,
          name: kp.name,
        }));
        // Mean confidence over keypoints (for confidence-bar / fallback gating).
        let sum = 0;
        for (const kp of kps) sum += (kp.confidence || 0);
        this.meanScore = kps.length ? sum / kps.length : 0;
        this.latest = kps;
      } else {
        this.latest = [];
        this.meanScore = 0;
      }
    } catch (err) {
      // Transient inference errors should not crash the loop.
      console.warn('[VideoPose] detect error:', err.message);
    } finally {
      this.busy = false;
    }
    return this.latest;
  }
}
