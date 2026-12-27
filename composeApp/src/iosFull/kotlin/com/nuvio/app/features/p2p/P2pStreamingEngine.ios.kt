package com.nuvio.app.features.p2p

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

actual object P2pStreamingEngine {
    private const val DISABLED_MESSAGE = "P2P disabled in this build"

    private val _state = MutableStateFlow<P2pStreamingState>(P2pStreamingState.Idle)
    actual val state: StateFlow<P2pStreamingState> = _state.asStateFlow()
    private val _cacheState = MutableStateFlow(P2pCacheUiState())
    actual val cacheState: StateFlow<P2pCacheUiState> = _cacheState.asStateFlow()

    actual suspend fun startStream(request: P2pStreamRequest): String {
        _state.value = P2pStreamingState.Error(DISABLED_MESSAGE)
        throw P2pStreamingException(DISABLED_MESSAGE)
    }

    actual suspend fun clearCache(): P2pCacheClearResult =
        P2pCacheClearResult(reclaimedBytes = 0L, remainingBytes = 0L, protectedBytes = 0L)

    actual fun stopStream() {
        _state.value = P2pStreamingState.Idle
    }

    actual fun shutdown() {
        _state.value = P2pStreamingState.Idle
    }

    actual suspend fun openDownloadStream(request: P2pStreamRequest): P2pDownloadStream =
        throw P2pStreamingException(DISABLED_MESSAGE)

    actual suspend fun downloadStreamStats(streamId: String): P2pDownloadStreamStats? = null

    actual suspend fun closeDownloadStream(streamId: String) = Unit
}
