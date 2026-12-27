package dev.demyanovsky.garage_obd_transport

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertIs
import kotlin.test.assertTrue

class RxQueueTest {
    @Test
    fun preservesChunkOrderAndClosesOnce() {
        val q = RxQueue()
        q.offerData(byteArrayOf(1, 2))
        q.offerData(byteArrayOf(3))
        q.offerClosed("connection_lost")
        val first = assertIs<RxItem.Data>(q.poll(10))
        assertTrue(first.bytes.contentEquals(byteArrayOf(1, 2)))
        val second = assertIs<RxItem.Data>(q.poll(10))
        assertTrue(second.bytes.contentEquals(byteArrayOf(3)))
        val closed = assertIs<RxItem.Closed>(q.poll(10))
        assertEquals("connection_lost", closed.errorCode)
    }

    @Test
    fun disconnectDrainsPendingBytesAndSignalsClosed() {
        val q = RxQueue()
        q.offerData(byteArrayOf(9, 9, 9))
        q.drainToClosed("disconnected")
        val item = assertIs<RxItem.Closed>(q.poll(10))
        assertEquals("disconnected", item.errorCode)
        assertEquals(null, q.poll(5))
    }

    @Test
    fun clearDropsStaleReconnectMarkerAndOldBytes() {
        val q = RxQueue()
        q.offerData(byteArrayOf(0x41))
        q.drainToClosed("reconnecting")
        q.clear()
        q.offerData(byteArrayOf(0x45, 0x4C, 0x4D))
        val first = assertIs<RxItem.Data>(q.poll(10))
        assertTrue(first.bytes.contentEquals(byteArrayOf(0x45, 0x4C, 0x4D)))
        assertEquals(null, q.poll(5))
    }

    @Test
    fun pollHonoursTimeout() {
        val q = RxQueue()
        val start = System.nanoTime()
        assertEquals(null, q.poll(30))
        val elapsedMs = (System.nanoTime() - start) / 1_000_000
        assertTrue(elapsedMs >= 20, "poll returned too early: $elapsedMs ms")
    }
}
