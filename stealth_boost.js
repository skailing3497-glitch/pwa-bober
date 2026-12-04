(function() {
    Object.defineProperty(document, 'hidden', { get: () => false });
    Object.defineProperty(document, 'visibilityState', { get: () => 'visible' });
    document.addEventListener('visibilitychange', e => e.stopImmediatePropagation(), true);
    setInterval(() => {
        document.querySelectorAll('.video-ads,.ytp-ad-module,ytd-promoted-sparkles-web-renderer,[id^="ad-"]').forEach(el => el.remove());
        const skip = document.querySelector('.ytp-ad-skip-button,.ytp-ad-skip-button-modern');
        if (skip) skip.click();
        const v = document.querySelector('video');
        if (v && document.querySelector('.ad-showing') && isFinite(v.duration)) v.currentTime = v.duration;
    }, 500);
})();