import React from 'react';

type Props = {
  avatar_url?: string | null;
  name?: string | null;
  size?: number;
  className?: string;
};

export default function UserAvatar({ avatar_url, name, size = 40, className = '' }: Props) {
  const fallback = `https://ui-avatars.com/api/?name=${encodeURIComponent(name || 'User')}&size=${Math.round(size)}`;
  const src = avatar_url || fallback;
  return (
    <img
      src={src}
      alt={name || 'avatar'}
      width={size}
      height={size}
      className={`rounded-full object-cover ${className}`}
      onError={(e) => { (e.currentTarget as HTMLImageElement).src = fallback; }}
    />
  );
}
