#! /usr/bin/env ruby

class ArrayDiff
  attr_accessor :a, :b, :matches
  def initialize(a, b)
    @a, @b = a.dup, b.dup
    @matches = []
    diff
    @a, @b = a.dup, b.dup
  end

  def show(msg="")
    puts "#{msg}A: #{@a}\nB: #{@b}\nMatches: #{@matches}"
  end

  def common_indices
    res_a = []
    res_b = []
    @matches.each { |m|
      ra, rb = m
      if ra.size == rb.size
        res_a += ra.to_a
        res_b += rb.to_a
      end
    }
    return [res_a,res_b]
  end
  
  def show_matches(a_title="< ", b_title="> ", both_title="= ")
    @matches.each { |m|
      ra, rb = m
      slicea = @a.slice(ra)
      sliceb = @b.slice(rb)
      if ra.size == rb.size
        prefix = both_title
        slice = slicea
      elsif rb.size == 0
        prefix = a_title
        slice = slicea
      else
        prefix = b_title
        slice = sliceb
      end
      if block_given?
        yield(prefix, slice)
      else
        puts "#{prefix}#{slice}"
      end
    }
  end
 
  def on_chunks(deleted, added, same)
    @matches.each { |m|
      ra, rb = m
      slicea = @a.slice(ra)
      sliceb = @b.slice(rb)
      if ra.size == rb.size
        same(slicea)
      elsif rb.size == 0
        deleted(slicea)
      else
        added(sliceb)
      end
    }
  end
 
  # How long does A[i..?] == B[j..?] ?
  def count_matches(i, j)
    n = 0
    while @a[i] && @b[j] && @a[i] == @b[j]
      n += 1
      i += 1
      j += 1
    end
    return n
  end
   
  def next_match
    i = 0       # start trying to match from index 0
    max = @a.length
    if @b.length > max
      max = @b.length
    end
    while i < max do
      bi = @b.index(@a[i])
      ai = @a.index(@b[i])
      na = nb = 0
      if bi then na = count_matches(i, bi) ; end
      if ai then nb = count_matches(ai, i) ; end
      if na > 0 || nb > 0
        # show("\nnext_match:\n")
        # puts "i: #{i}  ai: #{ai} bi: #{bi}  na: #{na}  nb: #{nb}"
        if na > nb
          return i, bi, na
        else
          return ai, i, nb
        end
      end
      i += 1
    end
  end
  
  def diff
    len = 0
    while @a[0] && @b[0] && (@a[0] == @b[0]) do
      @a.shift
      @b.shift
      len += 1
    end
    if len > 0
      @matches << [ 0...len, 0...len ]
    end
    # Because we shift off parts up to the end of a match, we need to
    # keep track of the [original] array indices,  stored in xi and xj.
    xi = xj = len
    while true
      # i and j are the indices in @a and @b of the next match (of length len)
      i, j, len = next_match
      if len.nil? || len == 0
        # No more matches,  so we exit the while loop, but check if there are any
        # leftover non matched things first.
        i = @a.length
        j = @b.length
      end
      if i != 0 then
        # Just A from xi...xi+i
        @matches << [ xi ... xi+i , xj ... xj ]
      end
      if j != 0 then
        # Just B from xj...xj+i
        @matches << [ xi ... xi , xj ... xj+j ]
      end
      if len.nil? || len == 0
        break
      end
      xi += i
      xj += j
      # Both from xi...xi+len,  xj...xj+len "
      @matches << [  xi...xi+len,  xj...xj+len ]
      
      xi += len
      xj += len
      # Discard the parts that are different.
      discard_a = @a.shift(i)
      discard_b = @b.shift(j)
      # Now discard (and check) the parts that are the same.
      slice_a = @a.shift(len)
      slice_b = @b.shift(len)
      # Check they are the same!
      if slice_a != slice_b
        puts "#{slice_a} != #{slice_b}"
        throw "error: slice_a != slice_b" 
      end
      if (@a.length == 0) && (@b.length == 0)
        break
      end
    end
  end

 
end
