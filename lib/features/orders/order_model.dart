import 'package:flutter/material.dart';

// ─── Order status ───

enum OrderStatus { processing, shipped, delivered, cancelled }

// ─── Tracking step ───

class TrackingStep {
  final String title;
  final String description;
  final String? timestamp;
  final bool isCompleted;
  final bool isCurrent;

  const TrackingStep({
    required this.title,
    required this.description,
    this.timestamp,
    this.isCompleted = false,
    this.isCurrent = false,
  });
}

// ─── Order item ───

class OrderItem {
  final String name;
  final String category;
  final String size;
  final int quantity;
  final double price;
  final Color imageColor;

  const OrderItem({
    required this.name,
    required this.category,
    required this.size,
    required this.quantity,
    required this.price,
    required this.imageColor,
  });
}

// ─── Order model ───

class OrderModel {
  final String id;
  final String date;
  final List<OrderItem> items;
  final double total;
  final OrderStatus status;
  final List<TrackingStep> trackingSteps;
  final String estimatedDelivery;

  const OrderModel({
    required this.id,
    required this.date,
    required this.items,
    required this.total,
    required this.status,
    required this.trackingSteps,
    this.estimatedDelivery = '',
  });

  String get statusLabel {
    switch (status) {
      case OrderStatus.processing:
        return 'PROCESSING';
      case OrderStatus.shipped:
        return 'SHIPPED';
      case OrderStatus.delivered:
        return 'DELIVERED';
      case OrderStatus.cancelled:
        return 'CANCELLED';
    }
  }

  String get statusMessage {
    switch (status) {
      case OrderStatus.processing:
        return 'Your order is being prepared.';
      case OrderStatus.shipped:
        return 'Your order is on its way.';
      case OrderStatus.delivered:
        return 'Your order has been delivered.';
      case OrderStatus.cancelled:
        return 'This order was cancelled.';
    }
  }
}

// ─── Pre-populated test data ───

final List<OrderModel> sampleOrders = [
  OrderModel(
    id: '#FF-00123',
    date: '24 May 2026',
    total: 7498,
    status: OrderStatus.shipped,
    estimatedDelivery: '29 May 2026',
    items: const [
      OrderItem(
        name: 'Structured Wool Overcoat',
        category: 'Outerwear',
        size: 'M',
        quantity: 1,
        price: 4999,
        imageColor: Color(0xFFE8E0D0),
      ),
      OrderItem(
        name: 'Slim Tapered Trousers',
        category: 'Bottoms',
        size: 'L',
        quantity: 1,
        price: 2499,
        imageColor: Color(0xFF3A3530),
      ),
    ],
    trackingSteps: const [
      TrackingStep(
        title: 'Order Placed',
        description: 'We have received your order.',
        timestamp: '24 May, 10:30 AM',
        isCompleted: true,
      ),
      TrackingStep(
        title: 'Order Confirmed',
        description: 'Your order has been confirmed.',
        timestamp: '24 May, 11:15 AM',
        isCompleted: true,
      ),
      TrackingStep(
        title: 'Dispatched',
        description: 'Your order has left the warehouse.',
        timestamp: '25 May, 02:40 PM',
        isCompleted: true,
      ),
      TrackingStep(
        title: 'Out for Delivery',
        description: 'Your order is out for delivery.',
        isCurrent: true,
      ),
      TrackingStep(
        title: 'Delivered',
        description: 'Your order has been delivered.',
      ),
    ],
  ),
  OrderModel(
    id: '#FF-00118',
    date: '18 May 2026',
    total: 4999,
    status: OrderStatus.delivered,
    estimatedDelivery: '23 May 2026',
    items: const [
      OrderItem(
        name: 'Cashmere Crew Knit',
        category: 'Knitwear',
        size: 'S',
        quantity: 1,
        price: 4999,
        imageColor: Color(0xFFE0D8CC),
      ),
    ],
    trackingSteps: const [
      TrackingStep(
        title: 'Order Placed',
        description: 'We have received your order.',
        timestamp: '18 May, 09:10 AM',
        isCompleted: true,
      ),
      TrackingStep(
        title: 'Order Confirmed',
        description: 'Your order has been confirmed.',
        timestamp: '18 May, 09:45 AM',
        isCompleted: true,
      ),
      TrackingStep(
        title: 'Dispatched',
        description: 'Your order has left the warehouse.',
        timestamp: '19 May, 01:20 PM',
        isCompleted: true,
      ),
      TrackingStep(
        title: 'Out for Delivery',
        description: 'Your order is out for delivery.',
        timestamp: '22 May, 08:30 AM',
        isCompleted: true,
      ),
      TrackingStep(
        title: 'Delivered',
        description: 'Your order has been delivered.',
        timestamp: '22 May, 04:15 PM',
        isCompleted: true,
      ),
    ],
  ),
  OrderModel(
    id: '#FF-00109',
    date: '02 May 2026',
    total: 11250,
    status: OrderStatus.processing,
    estimatedDelivery: '10 May 2026',
    items: const [
      OrderItem(
        name: 'Draped Coat',
        category: 'Outerwear',
        size: 'M',
        quantity: 1,
        price: 9990,
        imageColor: Color(0xFFD2CCC2),
      ),
      OrderItem(
        name: 'Ribbed Tank',
        category: 'Tops',
        size: 'S',
        quantity: 1,
        price: 1490,
        imageColor: Color(0xFFE5DDD1),
      ),
      OrderItem(
        name: 'Merino Turtleneck',
        category: 'Knitwear',
        size: 'M',
        quantity: 1,
        price: 4490,
        imageColor: Color(0xFFD5CFC5),
      ),
    ],
    trackingSteps: const [
      TrackingStep(
        title: 'Order Placed',
        description: 'We have received your order.',
        timestamp: '02 May, 03:20 PM',
        isCompleted: true,
      ),
      TrackingStep(
        title: 'Order Confirmed',
        description: 'Your order has been confirmed.',
        isCurrent: true,
      ),
      TrackingStep(
        title: 'Dispatched',
        description: 'Your order has left the warehouse.',
      ),
      TrackingStep(
        title: 'Out for Delivery',
        description: 'Your order is out for delivery.',
      ),
      TrackingStep(
        title: 'Delivered',
        description: 'Your order has been delivered.',
      ),
    ],
  ),
];
