# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    can :read, Listing
    can :read, Category

    return if user.blank?

    can :manage, :all
  end
end
