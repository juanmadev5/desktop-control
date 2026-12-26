enum VideoAction {
  playPause,
  rewind,
  forward,
  previous,
  next,
  skipIntro,
  toggleCaptions,
  toggleFullScreen,
  slower,
  faster,
}

/// Video sites with keyboard shortcuts of their own.
enum VideoSite {
  youtube('youtube.com', {
    VideoAction.playPause,
    VideoAction.rewind,
    VideoAction.forward,
    VideoAction.previous,
    VideoAction.next,
    VideoAction.toggleCaptions,
    VideoAction.toggleFullScreen,
    VideoAction.slower,
    VideoAction.faster,
  }),
  netflix('netflix.com', {
    VideoAction.playPause,
    VideoAction.rewind,
    VideoAction.forward,
    VideoAction.skipIntro,
    VideoAction.toggleFullScreen,
  });

  const VideoSite(this.address, this.actions);

  final String address;

  /// The actions the site has a shortcut for.
  final Set<VideoAction> actions;
}
