import { motion } from 'framer-motion';

export function Scene1() {
  return (
    <motion.section
      className="scene"
      style={{ background: 'radial-gradient(ellipse at 77% 48%, #295044 0%, #173c32 42%, #102f28 100%)' }}
      initial={{ opacity: 0, scale: 1.06 }}
      animate={{ opacity: 1, scale: 1 }}
      exit={{ opacity: 0, scale: 1.16, x: -22 }}
      transition={{ duration: 0.7, ease: 'easeOut' }}
    >
      <div className="grain" />
      <motion.div
        style={{ position: 'absolute', width: '56vmin', height: '56vmin', right: '-6vmin', top: '17%', borderRadius: '50%', border: '1px solid rgba(204,178,125,.68)', boxShadow: '0 0 0 2.2vmin rgba(204,178,125,.07), 0 0 0 5vmin rgba(204,178,125,.035)' }}
        initial={{ scale: 0.82, rotate: -18, opacity: 0.7 }}
        animate={{ scale: [0.82, 1.04, 1], rotate: 0, opacity: 1 }}
        transition={{ duration: 1.3, ease: 'easeOut' }}
      />
      <motion.div
        style={{ position: 'absolute', right: '18%', top: '39%', width: '12vmin', height: '12vmin', borderRadius: '50%', background: '#c9ad76', boxShadow: '0 0 5vmin rgba(201,173,118,.34)' }}
        initial={{ scale: 0.4, opacity: 0 }}
        animate={{ scale: [0.4, 1.12, 1], opacity: 1 }}
        transition={{ delay: 0.38, duration: 0.5, ease: 'easeOut' }}
      >
        <div style={{ position: 'absolute', width: '11vmin', height: '11vmin', borderRadius: '50%', background: '#1a4237', right: '-2.5vmin', top: '-1.7vmin' }} />
      </motion.div>
      {[0, 1, 2].map((i) => (
        <motion.span
          key={i}
          style={{ position: 'absolute', right: `${24 + i * 5}%`, top: `${32 - i * 2}%`, width: '1.1vmin', height: '1.1vmin', borderRadius: '50%', background: '#e1ca94' }}
          initial={{ scale: 0, opacity: 0 }}
          animate={{ scale: [0, 1.8, 1], opacity: [0, 1, 0.72] }}
          transition={{ delay: 0.42 + i * 0.46, duration: 0.42, ease: 'easeOut' }}
        />
      ))}
      <motion.div
        style={{ position: 'absolute', left: '8%', top: '28%', width: '42%', textAlign: 'right' }}
        initial={{ opacity: 0, y: 22 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ delay: 0.58, duration: 0.6, ease: 'easeOut' }}
      >
        <div className="arabic-body" style={{ color: '#ddc895', fontSize: '2.15vmin', letterSpacing: '.12em', marginBottom: '1.2vmin' }}>لحظةٌ تقترب</div>
        <h1 className="arabic-display" style={{ margin: 0, color: '#f7f3e7', fontSize: '8.4vmin', lineHeight: 1.1 }}>يقتربُ<br />الموعد</h1>
        <motion.p
          className="arabic-body"
          style={{ margin: '2.2vmin 0 0', color: '#d3d7c8', fontSize: '3.3vmin', lineHeight: 1.25 }}
          initial={{ opacity: 0, x: 18 }}
          animate={{ opacity: 1, x: 0 }}
          transition={{ delay: 2.02, duration: 0.48, ease: 'easeOut' }}
        >وتطمئنّ الروح</motion.p>
      </motion.div>
      <motion.div
        style={{ position: 'absolute', width: '3px', height: '34vmin', right: '26%', top: '29%', background: 'linear-gradient(transparent,#e7cc8c,transparent)', transformOrigin: 'bottom' }}
        initial={{ rotate: -76, scaleY: 0, opacity: 0 }}
        animate={{ rotate: 24, scaleY: 1, opacity: [0, 1, 0.8] }}
        transition={{ delay: 1.58, duration: 1.05, ease: 'easeOut' }}
      />
      <motion.div
        style={{ position: 'absolute', right: '12%', bottom: '10%', color: 'rgba(231,212,163,.62)', fontSize: '1.65vmin', letterSpacing: '.22em' }}
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        transition={{ delay: 1.1, duration: 0.4 }}
      >يَوْمٌ بِإِيقَاعِ الصَّلَاة</motion.div>
    </motion.section>
  );
}
