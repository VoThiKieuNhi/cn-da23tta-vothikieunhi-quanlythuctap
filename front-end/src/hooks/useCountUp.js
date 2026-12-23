import { useEffect, useState } from 'react'

const reduceMotion = () => typeof window !== 'undefined' && window.matchMedia?.('(prefers-reduced-motion: reduce)').matches

/** Đếm số từ 0 đến `target` khi hiển thị lần đầu (tắt khi người dùng chọn giảm chuyển động). */
export default function useCountUp(target, duration = 900) {
  const [value, setValue] = useState(() => (reduceMotion() || !Number.isFinite(target) ? target : 0))
  useEffect(() => {
    if (reduceMotion() || !Number.isFinite(target)) return undefined
    let frame
    const start = performance.now()
    const tick = now => {
      const t = Math.min(1, (now - start) / duration)
      setValue(Math.round(target * (1 - Math.pow(1 - t, 3))))
      if (t < 1) frame = requestAnimationFrame(tick)
    }
    frame = requestAnimationFrame(tick)
    return () => cancelAnimationFrame(frame)
  }, [target, duration])
  return Number.isFinite(target) ? value : target
}
